"""Construye y valida el dataset analítico consolidado a nivel pedido.

Replica la lógica y el grano de `sql/05_consolidated_order_dataset.sql`:
una fila por `order_id`, agregando primero artículos, pagos y reseñas
por pedido para evitar duplicaciones por relaciones uno-a-muchos.

Salida:
    data/exports/olist_orders_consolidated.csv
"""

from __future__ import annotations

from pathlib import Path
import numpy as np
import pandas as pd


ROOT_DIR = Path(__file__).resolve().parent.parent
RAW_DIR = ROOT_DIR / "data" / "raw"
EXPORTS_DIR = ROOT_DIR / "data" / "exports"
OUTPUT_PATH = EXPORTS_DIR / "olist_orders_consolidated.csv"


def load_raw_tables(raw_dir: Path) -> dict[str, pd.DataFrame]:
    """Carga únicamente los CSV necesarios desde data/raw/ sin modificarlos."""
    orders = pd.read_csv(raw_dir / "olist_orders_dataset.csv")
    customers = pd.read_csv(
        raw_dir / "olist_customers_dataset.csv",
        dtype={"customer_zip_code_prefix": str},
    )
    order_items = pd.read_csv(raw_dir / "olist_order_items_dataset.csv")
    order_payments = pd.read_csv(raw_dir / "olist_order_payments_dataset.csv")
    order_reviews = pd.read_csv(raw_dir / "olist_order_reviews_dataset.csv")

    # Asegura códigos postales de 5 dígitos con ceros a la izquierda.
    customers["customer_zip_code_prefix"] = (
        customers["customer_zip_code_prefix"].str.zfill(5)
    )

    return {
        "orders": orders,
        "customers": customers,
        "order_items": order_items,
        "order_payments": order_payments,
        "order_reviews": order_reviews,
    }


def build_consolidated_orders(tables: dict[str, pd.DataFrame]) -> pd.DataFrame:
    """Construye el DataFrame consolidado con una fila por order_id."""
    orders = tables["orders"].copy()
    customers = tables["customers"]
    order_items = tables["order_items"].copy()
    order_payments = tables["order_payments"]
    order_reviews = tables["order_reviews"]

    # 1. Agregaciones previas por order_id para evitar duplicaciones monetarias.
    order_items["item_total"] = order_items["price"] + order_items["freight_value"]
    items_por_pedido = (
        order_items.groupby("order_id", as_index=False)
        .agg(
            ventas_productos=("price", "sum"),
            flete=("freight_value", "sum"),
            valor_total_pedido=("item_total", "sum"),
            cantidad_items=("order_item_id", "count"),
        )
    )

    pagos_por_pedido = (
        order_payments.groupby("order_id", as_index=False)
        .agg(
            valor_pagado=("payment_value", "sum"),
            cantidad_registros_pago=("payment_sequential", "count"),
        )
    )

    resenas_por_pedido = (
        order_reviews.groupby("order_id", as_index=False)
        .agg(
            calificacion_promedio=("review_score", "mean"),
            cantidad_resenas=("review_score", "count"),
        )
    )

    # 2. Uniones LEFT desde orders preservando exactamente una fila por pedido.
    df = (
        orders.merge(
            customers[
                [
                    "customer_id",
                    "customer_unique_id",
                    "customer_zip_code_prefix",
                    "customer_city",
                    "customer_state",
                ]
            ],
            on="customer_id",
            how="left",
            validate="one_to_one",
        )
        .merge(items_por_pedido, on="order_id", how="left", validate="one_to_one")
        .merge(pagos_por_pedido, on="order_id", how="left", validate="one_to_one")
        .merge(resenas_por_pedido, on="order_id", how="left", validate="one_to_one")
    )

    # 3. Redondeo limpio de importes y calificaciones.
    for col in ("ventas_productos", "flete", "valor_total_pedido", "valor_pagado"):
        df[col] = df[col].round(2)
    df["calificacion_promedio"] = df["calificacion_promedio"].round(2)

    # 4. Conteos como enteros anulables (evita 1.0, 2.0 al exportar).
    for col in ("cantidad_items", "cantidad_registros_pago", "cantidad_resenas"):
        df[col] = df[col].astype("Int64")

    # 5. Variables derivadas de fecha y entrega (equivalentes a SQL).
    purchase_dt = pd.to_datetime(df["order_purchase_timestamp"])
    delivered_dt = pd.to_datetime(df["order_delivered_customer_date"])
    estimated_dt = pd.to_datetime(df["order_estimated_delivery_date"])

    entregado_con_fechas = (
        (df["order_status"] == "delivered")
        & delivered_dt.notna()
        & estimated_dt.notna()
    )
    entregado_con_compra = (
        (df["order_status"] == "delivered")
        & delivered_dt.notna()
        & purchase_dt.notna()
    )

    df["entrega_tardia"] = pd.Series(pd.NA, index=df.index, dtype="Int64")
    df.loc[entregado_con_fechas, "entrega_tardia"] = (
        delivered_dt[entregado_con_fechas] > estimated_dt[entregado_con_fechas]
    ).astype(int)

    # Equivalente a TIMESTAMPDIFF(DAY, purchase, delivered) en MySQL (truncado hacia cero).
    df["dias_desde_compra_hasta_entrega"] = pd.Series(
        pd.NA, index=df.index, dtype="Int64"
    )
    ts_days = np.trunc(
        (delivered_dt[entregado_con_compra] - purchase_dt[entregado_con_compra])
        .dt.total_seconds()
        / 86400.0
    ).astype(int)
    df.loc[entregado_con_compra, "dias_desde_compra_hasta_entrega"] = ts_days

    # Columnas adicionales útiles para Python y Power BI sin alterar el grano.
    df["dias_entrega_exactos"] = pd.Series(np.nan, index=df.index, dtype="float64")
    df.loc[entregado_con_compra, "dias_entrega_exactos"] = (
        (delivered_dt[entregado_con_compra] - purchase_dt[entregado_con_compra])
        .dt.total_seconds()
        / 86400.0
    ).round(2)

    df["diferencia_dias_vs_estimada"] = pd.Series(
        pd.NA, index=df.index, dtype="Int64"
    )
    df.loc[entregado_con_fechas, "diferencia_dias_vs_estimada"] = (
        delivered_dt[entregado_con_fechas].dt.normalize()
        - estimated_dt[entregado_con_fechas].dt.normalize()
    ).dt.days

    df["mes_compra"] = purchase_dt.dt.strftime("%Y-%m")

    # Orden de columnas: las 19 de sql/05_consolidated_order_dataset.sql primero.
    ordered_cols = [
        "order_id",
        "customer_id",
        "customer_unique_id",
        "order_status",
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date",
        "ventas_productos",
        "flete",
        "valor_total_pedido",
        "cantidad_items",
        "valor_pagado",
        "cantidad_registros_pago",
        "calificacion_promedio",
        "cantidad_resenas",
        "entrega_tardia",
        "dias_desde_compra_hasta_entrega",
        "customer_zip_code_prefix",
        "customer_city",
        "customer_state",
        "dias_entrega_exactos",
        "diferencia_dias_vs_estimada",
        "mes_compra",
    ]
    return df[ordered_cols]


def validate_consolidated(
    df: pd.DataFrame, tables: dict[str, pd.DataFrame]
) -> None:
    """Ejecuta controles estrictos contra los datos originales para evitar duplicaciones."""
    orders = tables["orders"]
    order_items = tables["order_items"]
    order_payments = tables["order_payments"]
    order_reviews = tables["order_reviews"]

    assert len(df) == len(orders), f"Filas esperadas {len(orders)}, obtenidas {len(df)}"
    assert df["order_id"].nunique() == len(orders), "Hay order_id duplicados."

    # Cobertura de tablas relacionadas.
    assert int(df["cantidad_items"].notna().sum()) == order_items["order_id"].nunique()
    assert (
        int(df["cantidad_registros_pago"].notna().sum())
        == order_payments["order_id"].nunique()
    )
    assert int(df["cantidad_resenas"].notna().sum()) == order_reviews["order_id"].nunique()

    # Conciliación exacta de totales monetarios y conteos de detalle.
    assert np.isclose(
        df["ventas_productos"].sum(), order_items["price"].sum(), atol=0.05
    ), "Diferencia en suma de ventas_productos."
    assert np.isclose(
        df["flete"].sum(), order_items["freight_value"].sum(), atol=0.05
    ), "Diferencia en suma de flete."
    assert np.isclose(
        df["valor_total_pedido"].sum(),
        (order_items["price"] + order_items["freight_value"]).sum(),
        atol=0.05,
    ), "Diferencia en suma de valor_total_pedido."
    assert int(df["cantidad_items"].sum()) == len(order_items)
    assert np.isclose(
        df["valor_pagado"].sum(), order_payments["payment_value"].sum(), atol=0.05
    ), "Diferencia en suma de valor_pagado."
    assert int(df["cantidad_registros_pago"].sum()) == len(order_payments)
    assert int(df["cantidad_resenas"].sum()) == len(order_reviews)

    # Conciliación de entregas.
    delivered_with_dates = int(df["entrega_tardia"].notna().sum())
    late_orders = int(df["entrega_tardia"].sum())
    late_pct = 100.0 * late_orders / delivered_with_dates

    print("=== VALIDACIÓN DEL DATASET CONSOLIDADO ===")
    print(f"Filas:                    {len(df):,}")
    print(f"Pedidos únicos:           {df['order_id'].nunique():,}")
    print(f"Pedidos con artículos:    {int(df['cantidad_items'].notna().sum()):,}")
    print(f"Pedidos con pagos:        {int(df['cantidad_registros_pago'].notna().sum()):,}")
    print(f"Pedidos con reseñas:      {int(df['cantidad_resenas'].notna().sum()):,}")
    print(f"Total líneas artículos:   {int(df['cantidad_items'].sum()):,}")
    print(f"Total registros pago:     {int(df['cantidad_registros_pago'].sum()):,}")
    print(f"Total reseñas:            {int(df['cantidad_resenas'].sum()):,}")
    print(f"Suma ventas_productos:    {df['ventas_productos'].sum():,.2f}")
    print(f"Suma flete:               {df['flete'].sum():,.2f}")
    print(f"Suma valor_total_pedido:  {df['valor_total_pedido'].sum():,.2f}")
    print(f"Suma valor_pagado:        {df['valor_pagado'].sum():,.2f}")
    print(f"Entregados con fechas:    {delivered_with_dates:,}")
    print(f"Entregas tardías:         {late_orders:,} ({late_pct:.2f}%)")
    print("Todas las validaciones de anti-duplicación pasaron correctamente.")


def main() -> None:
    tables = load_raw_tables(RAW_DIR)
    df = build_consolidated_orders(tables)
    validate_consolidated(df, tables)

    EXPORTS_DIR.mkdir(parents=True, exist_ok=True)
    df.to_csv(OUTPUT_PATH, index=False, encoding="utf-8")
    size_mb = OUTPUT_PATH.stat().st_size / (1024 * 1024)
    print(f"\nArchivo generado: {OUTPUT_PATH} ({size_mb:.2f} MB)")


if __name__ == "__main__":
    main()
