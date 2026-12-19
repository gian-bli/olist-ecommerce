"""Perfilado reproducible de los nueve archivos CSV originales en data/raw/.

No modifica ningún archivo de data/raw/. Genera un resumen estructurado en
formato Markdown con dimensiones, tipos detectados, valores no nulos, únicos,
valores faltantes y rangos de fechas.

Uso:
    python python/profile_data.py
    python python/profile_data.py --output reports/data_profile.md
"""

from __future__ import annotations

import argparse
from pathlib import Path
import pandas as pd


ROOT_DIR = Path(__file__).resolve().parent.parent
RAW_DIR = ROOT_DIR / "data" / "raw"
DEFAULT_OUTPUT = ROOT_DIR / "reports" / "data_profile.md"

DATE_COLUMNS = (
    "order_purchase_timestamp",
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date",
    "order_estimated_delivery_date",
    "shipping_limit_date",
    "review_creation_date",
    "review_answer_timestamp",
)


def profile_csv(csv_path: Path) -> list[str]:
    """Construye las secciones Markdown de perfilado para un archivo CSV."""
    df = pd.read_csv(csv_path)
    lines = [
        f"## `{csv_path.name}`",
        "",
        f"Filas: **{len(df):,}**  ",
        f"Columnas: **{df.shape[1]}**",
        "",
        "| Columna | Tipo detectado | Valores no nulos | Valores únicos |",
        "|---|---:|---:|---:|",
    ]

    for col in df.columns:
        dtype_name = str(df[col].dtype)
        if dtype_name == "object":
            dtype_name = "str"
        lines.append(
            f"| `{col}` | `{dtype_name}` | {df[col].notna().sum():,} | {df[col].nunique(dropna=True):,} |"
        )

    lines.extend(["", "### Valores faltantes", ""])
    nulls = df.isna().sum()
    nulls = nulls[nulls > 0].sort_values(ascending=False)
    if nulls.empty:
        lines.append("No se detectaron valores faltantes.")
    else:
        lines.extend(
            [
                "| Columna | Faltantes | Porcentaje |",
                "|---|---:|---:|",
            ]
        )
        for col, count in nulls.items():
            pct = 100.0 * count / len(df)
            lines.append(f"| `{col}` | {int(count):,} | {pct:.2f}% |")

    for col in df.columns:
        if col in DATE_COLUMNS:
            parsed = pd.to_datetime(df[col], errors="coerce").dropna()
            if not parsed.empty:
                lines.extend(
                    [
                        "",
                        f"Rango de `{col}`: {parsed.min()} a {parsed.max()}.",
                    ]
                )

    lines.append("")
    return lines


def build_profile_markdown(raw_dir: Path) -> str:
    """Perfila todos los CSV de raw_dir en orden alfabético."""
    csv_files = sorted(raw_dir.glob("*.csv"))
    if not csv_files:
        raise FileNotFoundError(f"No se encontraron archivos CSV en {raw_dir}")

    lines = [
        "# Perfil inicial de los datos",
        "",
        "Este informe se generó automáticamente desde los CSV originales.",
        "",
    ]
    for csv_path in csv_files:
        lines.extend(profile_csv(csv_path))

    return "\n".join(lines).rstrip() + "\n"


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Perfila los CSV originales de data/raw/."
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=None,
        help="Ruta opcional para guardar el informe Markdown (ej. reports/data_profile.md).",
    )
    args = parser.parse_args()

    markdown = build_profile_markdown(RAW_DIR)
    if args.output is not None:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(markdown, encoding="utf-8")
        print(f"Informe guardado en: {args.output}")
    else:
        print(markdown)


if __name__ == "__main__":
    main()
