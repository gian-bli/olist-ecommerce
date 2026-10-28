# Proceso ETL

## Extract: extracción

La fuente es el Brazilian E-Commerce Public Dataset by Olist. Se descargan nueve archivos CSV: pedidos, clientes, artículos, productos, vendedores, pagos, reseñas, geolocalización y traducciones de categorías.

La extracción conserva los archivos originales en `data/raw/`. Se registra la fuente y no se editan los archivos de entrada.

## Transform: transformación

Las transformaciones iniciales incluyen:

- Conversión de fechas a `DATETIME` en MySQL.
- Conversión de importes a `DECIMAL`.
- Preservación de códigos postales como texto de cinco caracteres.
- Tratamiento de cadenas vacías como valores faltantes cuando corresponde.
- Corrección de saltos de línea internos en copias de reseñas y geolocalización para permitir una carga segura en MySQL.
- Agregación de artículos, pagos y reseñas por `order_id` antes de las uniones analíticas.
- Creación de variables como `entrega_tardia`, `dias_desde_compra_hasta_entrega` y `valor_total_pedido`.

## Load: carga

Los CSV se cargan en tablas MySQL mediante `LOAD DATA LOCAL INFILE`. Se validan los conteos esperados y se revisan las relaciones antes del análisis.

La salida analítica principal será un dataset a nivel pedido con 99.441 filas, una por `order_id`.

## Controles de calidad

Se revisan:

- Conteos de filas por tabla.
- Identificadores únicos y duplicados.
- Valores faltantes.
- Estados de los pedidos.
- Pedidos sin artículos, pagos o reseñas.
- Riesgos de duplicación al unir tablas de detalle.
- Rangos de fechas y valores extremos.

## Trazabilidad

Cada hallazgo se vincula a una consulta SQL. Las transformaciones se documentan en este archivo y en `docs/data_dictionary.md`. Las conclusiones de negocio se guardan en `reports/`.
