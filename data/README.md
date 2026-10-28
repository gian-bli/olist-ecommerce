# Datos del proyecto

## `raw/`

Contiene los nueve archivos CSV originales del dataset público de Olist. Estos archivos se conservan sin modificar para que el análisis sea reproducible:

- `olist_customers_dataset.csv`
- `olist_geolocation_dataset.csv`
- `olist_order_items_dataset.csv`
- `olist_order_payments_dataset.csv`
- `olist_order_reviews_dataset.csv`
- `olist_orders_dataset.csv`
- `olist_products_dataset.csv`
- `olist_sellers_dataset.csv`
- `product_category_name_translation.csv`

## `processed/`

Contiene copias o transformaciones necesarias para compatibilidad con MySQL, especialmente archivos con saltos de línea o formatos que requieren limpieza antes de la carga.

## `exports/`

Contendrá los datasets analíticos exportados desde MySQL para utilizarlos en Python y Power BI. La exportación principal será una fila por pedido.

## Regla de trabajo

Los archivos de `raw/` no se modifican. Toda limpieza o transformación debe realizarse en `processed/`, en MySQL o mediante el notebook de Python, dejando documentado el resultado.

## Fuente

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
