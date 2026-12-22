# Reporte final — Análisis de comercio electrónico brasileño (Olist)

## 1. Objetivo

Analizar el desempeño comercial, logístico, de satisfacción y de retención del **Brazilian E-Commerce Public Dataset by Olist** mediante un flujo reproducible extremo a extremo:

`CSV originales (data/raw/) → MySQL (olist_ecommerce) → validación y modelo EER → análisis SQL → dataset consolidado (data/exports/) → Python/Jupyter → Power BI → hallazgos y recomendaciones.`

## 2. Datos y alcance

- **Fuente:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (datos públicos, anonimizados, periodo principal 2016–2018).
- **Volumen:** 9 archivos CSV originales intactos en `data/raw/`, con **99.441 pedidos**, **96.096 clientes únicos**, **112.650 líneas de artículo**, **32.951 productos**, **3.095 vendedores**, **103.886 registros de pago**, **99.224 reseñas**, **1.000.163 registros de geolocalización** y **71 traducciones de categorías**.
- **Alcance financiero:** se reporta valor de artículos (`price`), flete (`freight_value`) y valor pagado (`payment_value`). No se calcula utilidad ni margen porque la fuente carece de costos y comisiones.

## 3. Metodología y controles de calidad

1. **Modelado relacional en MySQL (`sql/01_schema_mysql.sql`):** nueve tablas con índices y seis `FOREIGN KEY` verificadas. El diagrama físico generado en MySQL Workbench se conserva en `docs/diagrams/` (`.mwb` y `.png`). Se alineó la clave primaria de `olist_order_reviews_dataset` con `review_row_id INT AUTO_INCREMENT` para resolver los **814 `review_id` duplicados** del CSV original.
2. **Regla anti-duplicación (`sql/05_consolidated_order_dataset.sql` y `python/build_consolidated_dataset.py`):** artículos, pagos y reseñas se agregan por `order_id` antes de unirse a `orders`. Todas las sumas monetarias y conteos concilian exactamente contra `data/raw/`.
3. **Deduplicación en puntualidad por vendedor (`sql/04_business_analysis.sql`):** se corrigió el cálculo preliminar de retraso por vendedor deduplicando `(order_id, seller_id)` antes de agregar.
4. **Análisis exploratorio y validación (`python/notebooks/01_exploratory_analysis.ipynb`):** notebook ejecutado en Python `3.13` con 7 visualizaciones guardadas en `reports/figures/`, tablas resumen en `data/exports/` y prueba no paramétrica *Mann-Whitney U*.
5. **Capa semántica en Power BI (`powerbi/Olist.pbip`):** modelo limpio sin relación espuria entre `Orders` y `Pagos`, tabla calendario `DimFecha`, 20 medidas DAX documentadas y tema visual `olist_theme.json`.

## 4. Principales resultados validados

| Área | Métrica clave | Resultado | Referencia |
|---|---|---:|---|
| **Crecimiento** | Mes pico de pedidos (artículos) | Noviembre 2017 (`7.451` pedidos; BRL `1.179.143,77`) | [01_monthly_sales_findings.md](01_monthly_sales_findings.md) |
| **Ventas totales** | Valor artículos / flete / pagado | BRL `13.591.643,70` / `2.251.909,54` / `16.008.872,12` | `olist_orders_consolidated.csv` |
| **Categorías** | Líder en valor / líder en pedidos | `beleza_saude` (BRL `1,26M`) / `cama_mesa_banho` (`9.417` pedidos) | [02_category_findings.md](02_category_findings.md) |
| **Estados** | Pedidos entregados | `96.478` (`97,02%` del total) | [03_order_status_findings.md](03_order_status_findings.md) |
| **Entregas** | Tiempo promedio / entregas tardías | `12,56` días exactos (`12,54` `HOUR/24`) / `7.826` (`8,11%`) | [04_delivery_findings.md](04_delivery_findings.md) |
| **Satisfacción** | Calificación puntual vs tardía | `4,29` (`9,19%` ≤2★) vs `2,57` (`53,99%` ≤2★) | [05_delivery_satisfaction_findings.md](05_delivery_satisfaction_findings.md) |
| **Recompra** | Todos los estados / solo entregados | `3,12%` (`2.997`/`96.096`) / `3,00%` (`2.801`/`93.358`) | [06_customer_repurchase_findings.md](06_customer_repurchase_findings.md) |
| **Pagos** | Tarjeta de crédito / boleto | `76,94%` pedidos (`78,34%` valor) / `19,90%` pedidos | [07_payment_findings.md](07_payment_findings.md) |
| **Vendedores** | Concentración geográfica Top 20 | `15 SP`, `3 RJ`, `1 BA`, `1 MG` | [08_seller_findings.md](08_seller_findings.md) |
| **Puntualidad vendedor** | Mayor tasa tardía (≥100 entregados) | `06a2c3af` (MA): `23,14%` (`90`/`389`) vs `8,11%` global | [09_seller_delivery_findings.md](09_seller_delivery_findings.md) |

## 5. Limitaciones

- **Datos históricos y anonimizados:** reflejan la operación entre 2016 y 2018; septiembre de 2018 contiene solo 1 pedido con artículos y no debe leerse como caída comercial.
- **Sin rentabilidad:** no existen datos de costo de producto, comisiones ni devoluciones netas.
- **Asociación, no causalidad:** la menor calificación en entregas tardías es una asociación estadística fuerte (*Mann-Whitney U*, `p < 0.001`), pero no prueba causalidad sin controlar por categoría, vendedor y distancia.
- **Ventana de recompra:** la tasa de `3,12%` depende del tiempo disponible tras la primera compra en el periodo observado.
- **Atribución en pedidos multi-vendedor:** la fecha de entrega del pedido se asigna a cada vendedor participante en ese pedido.

## 6. Recomendaciones de negocio

1. **Priorizar la puntualidad logística como palanca de experiencia:** monitorear estados con mayor retraso (p. ej., AL, MA, PI, CE, SE) y vendedores de alto volumen por encima del promedio de `8,11%` para revisar plazos prometidos y transportistas.
2. **Gestionar categorías por cuadrantes (volumen, ticket y flete):** combinar categorías de escala (`beleza_saude`, `cama_mesa_banho`) con categorías de alto margen percibido/ticket (`relogios_presentes`, `pcs`) y evaluar alternativas logísticas en muebles (flete ~`25%–26%`).
3. **Impulsar la retención post-primera compra:** dado que `96,88%` de los clientes realiza un solo pedido observado, experimentar con campañas de segunda compra segmentadas por categoría y experiencia de entrega.
4. **Sostener la fricción baja en pagos:** mantener opciones competitivas de pago con tarjeta de crédito en cuotas (principal medio por volumen y valor) y boleto bancario (`19,90%` de los pedidos).

## 7. Estado de entregables

- **Completado:** datos crudos auditados, esquema y consultas SQL (1–9 + consolidado), modelo EER (`.mwb` y `.png`), dataset analítico y tablas resumen en `data/exports/`, notebook ejecutado con 7 figuras en `reports/figures/`, reportes 01–09, diccionario de datos, reporte final y modelo semántico `.pbip` en Power BI (relaciones, `DimFecha`, 20 medidas DAX y tema visual).
- **Pendiente (trabajo visual en Power BI Desktop):** armar los gráficos de las 3 páginas (`Ventas y productos`, `Operaciones y entregas`, `Clientes y retención`) y guardar las capturas en `powerbi/screenshots/`.
