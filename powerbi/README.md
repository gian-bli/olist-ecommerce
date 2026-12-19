# Dashboards en Power BI

Especificación técnica y funcional de los tres dashboards planificados para comunicar los resultados del análisis de Olist en **Power BI Desktop**.

> **Estado actual:** especificación y medidas DAX listas. Los archivos `.pbix` y las capturas finales en `powerbi/screenshots/` están **pendientes** de construirse en Power BI Desktop.

---

## 1. Fuentes de datos

Los dashboards se construyen a partir de los datasets ya validados en `data/exports/`:

| Archivo | Grano | Uso principal |
|---|---|---|
| `data/exports/olist_orders_consolidated.csv` | 1 fila por `order_id` (99.441 filas) | Tabla de hechos principal (`Orders`): ventas, flete, pagos, reseñas, fechas, estado, puntualidad y cliente |
| `data/exports/olist_monthly_summary.csv` | 1 fila por `mes_compra` | Control rápido de evolución mensual |
| `data/exports/olist_category_summary.csv` | 1 fila por categoría | Ventas, pedidos, ticket promedio y % de flete por categoría |
| `data/exports/olist_payment_summary.csv` | 1 fila por `payment_type` | Distribución de métodos de pago y cuotas promedio |
| `data/exports/olist_seller_summary.csv` | 1 fila por `seller_id` | Ranking de ventas y puntualidad deduplicada por vendedor |

> **Regla crítica de modelado:** si se requiere filtrado cruzado interactivo entre fecha, categoría y vendedor al mismo tiempo, cargar también `olist_order_items_dataset.csv` y `olist_products_dataset.csv` desde `data/raw/`, manteniendo una relación `1:*` desde `Orders[order_id]` hacia `OrderItems[order_id]`, **sin sumar columnas de `Orders` cuando se agrupa por categoría o vendedor** (usar siempre las columnas de `OrderItems` para importes por producto/vendedor).

### Ajustes recomendados en Power Query

- **`Orders` (`olist_orders_consolidated.csv`):**
  - `customer_zip_code_prefix`: mantener como **Texto** (evita perder ceros a la izquierda como `03149`).
  - `order_purchase_timestamp`, `order_approved_at`, `order_delivered_carrier_date`, `order_delivered_customer_date`, `order_estimated_delivery_date`: tipo **Fecha/Hora**.
  - `ventas_productos`, `flete`, `valor_total_pedido`, `valor_pagado`: tipo **Número decimal**.
  - `cantidad_items`, `cantidad_registros_pago`, `cantidad_resenas`, `entrega_tardia`, `dias_desde_compra_hasta_entrega`, `diferencia_dias_vs_estimada`: tipo **Número entero**.
  - `dias_entrega_exactos`, `calificacion_promedio`: tipo **Número decimal**.
- **`Vendedores` (`olist_seller_summary.csv`):**
  - `pedidos_entregados` y `entregas_tardias`: convertir a **Número entero** (el CSV puede mostrar `.0` por los nulos).
- **Tabla de calendario (`DimFecha`):** crear con DAX para filtrar consistentemente por año, trimestre y mes:

```dax
DimFecha =
ADDCOLUMNS (
    CALENDAR ( DATE ( 2016, 9, 1 ), DATE ( 2018, 10, 31 ) ),
    "Año", YEAR ( [Date] ),
    "Mes Num", MONTH ( [Date] ),
    "Mes", FORMAT ( [Date], "yyyy-mm" ),
    "Mes Nombre", FORMAT ( [Date], "mmm yyyy" ),
    "Trimestre", "T" & QUARTER ( [Date] )
)
```

Relacionar `DimFecha[Date]` (`1`) → `Orders[FechaCompra]` (`*`), donde `FechaCompra = DATEVALUE ( Orders[order_purchase_timestamp] )` (o columna `Date` extraída en Power Query).

---

## 2. Medidas DAX y valores de control

Todas las métricas se reconcilian con MySQL (`sql/03`–`sql/05`) y Python (`python/notebooks/01_exploratory_analysis.ipynb`).

### Ventas y pedidos

```dax
Total Pedidos = COUNTROWS ( Orders )

Pedidos con Articulos =
CALCULATE ( COUNTROWS ( Orders ), Orders[cantidad_items] >= 1 )

Ventas Productos = SUM ( Orders[ventas_productos] )

Total Flete = SUM ( Orders[flete] )

Valor Total Articulos + Flete = SUM ( Orders[valor_total_pedido] )

Total Pagado = SUM ( Orders[valor_pagado] )

Ticket Promedio =
DIVIDE ( [Valor Total Articulos + Flete], [Pedidos con Articulos] )
```

### Operaciones, entregas y satisfacción

```dax
Pedidos Entregados =
CALCULATE ( COUNTROWS ( Orders ), Orders[order_status] = "delivered" )

% Pedidos Entregados =
DIVIDE ( [Pedidos Entregados], [Total Pedidos] )

Pedidos Entregados con Fechas =
CALCULATE ( COUNTROWS ( Orders ), NOT ISBLANK ( Orders[entrega_tardia] ) )

Entregas Tardias =
CALCULATE ( SUM ( Orders[entrega_tardia] ), NOT ISBLANK ( Orders[entrega_tardia] ) )

% Entregas Tardias =
DIVIDE ( [Entregas Tardias], [Pedidos Entregados con Fechas] )

Dias Promedio Entrega =
AVERAGE ( Orders[dias_entrega_exactos] )

Dif Promedio vs Estimada (Dias) =
AVERAGE ( Orders[diferencia_dias_vs_estimada] )

Calificacion Promedio =
AVERAGE ( Orders[calificacion_promedio] )

% Calificacion Baja (<=2) =
VAR ConResena =
    CALCULATE (
        COUNTROWS ( Orders ),
        NOT ISBLANK ( Orders[calificacion_promedio] )
    )
VAR Bajas =
    CALCULATE (
        COUNTROWS ( Orders ),
        NOT ISBLANK ( Orders[calificacion_promedio] ),
        Orders[calificacion_promedio] <= 2
    )
RETURN
    DIVIDE ( Bajas, ConResena )
```

### Clientes y retención

```dax
Clientes Unicos = DISTINCTCOUNT ( Orders[customer_unique_id] )

Clientes Recurrentes =
COUNTROWS (
    FILTER (
        VALUES ( Orders[customer_unique_id] ),
        CALCULATE ( COUNTROWS ( Orders ) ) > 1
    )
)

Tasa Recompra % =
DIVIDE ( [Clientes Recurrentes], [Clientes Unicos] )

Pedidos por Cliente =
DIVIDE ( [Total Pedidos], [Clientes Unicos] )
```

### Tabla de validación esperada (sin filtros aplicados)

| Medida | Valor esperado |
|---|---:|
| `Total Pedidos` | `99.441` |
| `Pedidos con Articulos` | `98.666` |
| `Ventas Productos` | `13.591.643,70` |
| `Total Flete` | `2.251.909,54` |
| `Valor Total Articulos + Flete` | `15.843.553,24` |
| `Total Pagado` | `16.008.872,12` |
| `Pedidos Entregados` / `%` | `96.478` / `97,02%` |
| `Pedidos Entregados con Fechas` | `96.470` |
| `Entregas Tardias` / `%` | `7.826` / `8,11%` |
| `Dias Promedio Entrega` *(continuo)* | `12,56` *(MySQL `HOUR/24`: `12,54`)* |
| `Dif Promedio vs Estimada (Dias)` *(`DATEDIFF`)* | `-11,88` *(continuo: `-11,18`)* |
| `Clientes Unicos` / `Recurrentes` / `Tasa Recompra %` | `96.096` / `2.997` / `3,12%` *(solo entregados: `3,00%`)* |
| `Calificacion Promedio` puntual vs tardía | `4,29` vs `2,57` |

---

## 3. Especificación de los tres dashboards

### Paleta visual sugerida (consistente con `reports/figures/`)

- **Primario / títulos:** `#1E3A5F` (azul marino)
- **Acento principal:** `#2563EB` (azul)
- **Positivo / a tiempo:** `#0D9488` (verde azulado)
- **Destacado / alerta media:** `#D97706` (ámbar)
- **Riesgo / tardío:** `#DC2626` (rojo)
- **Neutro / referencia:** `#64748B` (gris pizarra)
- **Fondo de página:** `#F8FAFC` con tarjetas blancas `#FFFFFF`

### Dashboard 1: Ventas y productos

**Pregunta de negocio:** *¿Cómo evolucionan las ventas y qué categorías explican el resultado?*

- **Tarjetas KPI (fila superior):** `Pedidos con Articulos`, `Ventas Productos`, `Total Flete`, `Valor Total Articulos + Flete`, `Ticket Promedio`.
- **Visuales principales:**
  1. Gráfico combinado columnas + línea: pedidos y valor total por `mes_compra` (destacar `2017-11` y excluir o anotar `2018-09` parcial).
  2. Gráfico de línea: evolución mensual del `Ticket Promedio`.
  3. Barras horizontales: Top 10–15 categorías por `ventas_productos` (desde `olist_category_summary.csv`).
  4. Dispersión: `pedidos` (eje X) vs `ticket_promedio_pedido` (eje Y, escala logarítmica), color = `pct_flete_sobre_ventas`.
  5. Barras horizontales / tabla compacta: métodos de pago (`pct_pedidos` vs `pct_valor` desde `olist_payment_summary.csv`).
- **Segmentadores:** Año/Mes (`DimFecha`), `order_status`, `customer_state`.
- **Captura esperada:** `powerbi/screenshots/dashboard_01_ventas_productos.png`.

### Dashboard 2: Operaciones y entregas

**Pregunta de negocio:** *¿Dónde se producen los retrasos y cómo se relacionan con la satisfacción?*

- **Tarjetas KPI (fila superior):** `Pedidos Entregados`, `% Pedidos Entregados`, `Dias Promedio Entrega`, `% Entregas Tardias`, `Dif Promedio vs Estimada (Dias)`.
- **Visuales principales:**
  1. Barras horizontales: distribución de pedidos por `order_status`.
  2. Histograma / columnas agrupadas: distribución de `dias_entrega_exactos` y `diferencia_dias_vs_estimada`.
  3. Barras horizontales (o mapa de Brasil): `% Entregas Tardias` por `customer_state` (filtrar estados con ≥200 pedidos entregados; línea de referencia `8,11%`).
  4. Tabla / barras: vendedores con mayor `% entregas tardias` (`olist_seller_summary.csv`, filtro `pedidos_entregados >= 100`, con línea de referencia `8,11%`).
  5. Columnas comparativas: `Calificacion Promedio` y `% Calificacion Baja (<=2)` separando `entrega_tardia = 0` (a tiempo) vs `1` (tardía).
- **Segmentadores:** Año/Mes, `customer_state`, `seller_state`, mínimo de pedidos entregados.
- **Nota metodológica visible al pie:** *"La relación entre retrasos y calificaciones es asociativa; no implica causalidad."*
- **Captura esperada:** `powerbi/screenshots/dashboard_02_operaciones_entregas.png`.

### Dashboard 3: Clientes y retención

**Pregunta de negocio:** *¿Qué comportamiento tienen los clientes y qué oportunidades existen para aumentar la recompra?*

- **Tarjetas KPI (fila superior):** `Clientes Unicos`, `Clientes Recurrentes`, `Tasa Recompra %`, `Pedidos por Cliente`, `Calificacion Promedio`.
- **Visuales principales:**
  1. Barras verticales: distribución de clientes únicos según cantidad de pedidos (`1`, `2`, `3`, `4+`).
  2. Comparativo en tarjeta/barras: tasa de recompra con todos los estados (`3,12%`) vs solo entregados (`3,00%`).
  3. Barras horizontales: Top 10 estados (`customer_state`) por clientes únicos y tasa de recompra.
  4. Gráfico de barras agrupadas: métodos de pago (`credit_card`, `boleto`, `voucher`, `debit_card`) comparando `% pedidos` y `% valor pagado`.
  5. Barras verticales: cuotas promedio / distribución de pagos con tarjeta de crédito (opcional conectando `olist_order_payments_dataset.csv`).
- **Segmentadores:** Año/Mes, `order_status` (permite alternar rápido a `delivered`), `customer_state`.
- **Nota metodológica visible al pie:** *"La recompra observada depende de la ventana temporal disponible para cada cliente."*
- **Captura esperada:** `powerbi/screenshots/dashboard_03_clientes_retencion.png`.

---

## 4. Checklist de construcción y publicación

- [ ] Cargar los CSV de `data/exports/` en Power BI Desktop y aplicar los tipos de Power Query indicados.
- [ ] Crear `DimFecha` y verificar la relación con `Orders`.
- [ ] Pegar las medidas DAX y comprobar que coinciden con la tabla de validación esperada.
- [ ] Diseñar las 3 páginas con paleta consistente y notas metodológicas al pie.
- [ ] Guardar el archivo localmente (p. ej. `powerbi/olist_ecommerce_dashboards.pbix`).
- [ ] Exportar capturas ligeras (`1920x1080` o `1600x900` PNG) en `powerbi/screenshots/`.
- [ ] Enlazar las capturas en el `README.md` principal.
