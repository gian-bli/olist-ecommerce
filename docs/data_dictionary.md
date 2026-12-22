# Diccionario de datos

Documentación verificada de las nueve tablas originales (`data/raw/`), su modelo relacional en MySQL (`olist_ecommerce`) y el dataset analítico consolidado (`data/exports/olist_orders_consolidated.csv`).

Para el perfil detallado columna por columna generado automáticamente desde los CSV, consultar [reports/data_profile.md](../reports/data_profile.md).

## 1. Tablas originales (`data/raw/`)

### `olist_orders_dataset`
- **Grano:** 1 fila por pedido (`99.441` filas).
- **Clave primaria:** `order_id` (`CHAR(32)`).
- **Claves foráneas:** `customer_id` → `olist_customers_dataset(customer_id)`.
- **Campos principales:** `order_status` (`VARCHAR(20)`), `order_purchase_timestamp`, `order_approved_at`, `order_delivered_carrier_date`, `order_delivered_customer_date`, `order_estimated_delivery_date` (`DATETIME`).
- **Valores faltantes relevantes:** `order_delivered_customer_date` (`2.965`, `2,98%`), `order_delivered_carrier_date` (`1.783`, `1,79%`), `order_approved_at` (`160`, `0,16%`). Entre los pedidos `delivered`, **8** no tienen fecha real de entrega.
- **Observaciones:** tabla central del modelo.

### `olist_customers_dataset`
- **Grano:** 1 fila por `customer_id` asignado al pedido (`99.441` filas).
- **Clave primaria:** `customer_id` (`CHAR(32)`).
- **Identificador de persona:** `customer_unique_id` (`96.096` únicos). **Usar siempre `customer_unique_id` para medir recompra.**
- **Campos de ubicación:** `customer_zip_code_prefix` (`CHAR(5)` como texto para preservar ceros iniciales), `customer_city`, `customer_state` (`CHAR(2)`).
- **Valores faltantes:** ninguno.

### `olist_order_items_dataset`
- **Grano:** 1 fila por línea de artículo dentro de un pedido (`112.650` filas; `98.666` pedidos únicos).
- **Clave primaria:** compuesta `(order_id, order_item_id)`.
- **Claves foráneas:** `order_id` → `orders`, `product_id` → `products`, `seller_id` → `sellers`.
- **Campos principales:** `shipping_limit_date` (`DATETIME`), `price` (`DECIMAL(10,2)`), `freight_value` (`DECIMAL(10,2)`).
- **Valores faltantes:** ninguno.
- **Riesgo de duplicación:** relación `1:N` con `orders`. Agregar siempre por `order_id` antes de unir con pagos o reseñas.

### `olist_products_dataset`
- **Grano:** 1 fila por producto (`32.951` filas).
- **Clave primaria:** `product_id` (`CHAR(32)`).
- **Campos principales:** `product_category_name` (en portugués), `product_name_lenght`, `product_description_lenght`, `product_photos_qty`, `product_weight_g`, `product_length_cm`, `product_height_cm`, `product_width_cm`.
- **Valores faltantes relevantes:** `product_category_name`, longitudes y fotos (`610` productos, `1,85%`); peso y dimensiones (`2` productos, `0,01%`).

### `olist_sellers_dataset`
- **Grano:** 1 fila por vendedor (`3.095` filas).
- **Clave primaria:** `seller_id` (`CHAR(32)`).
- **Campos de ubicación:** `seller_zip_code_prefix` (`CHAR(5)`), `seller_city`, `seller_state` (`CHAR(2)`).
- **Valores faltantes:** ninguno.

### `olist_order_payments_dataset`
- **Grano:** 1 fila por transacción/medio de pago de un pedido (`103.886` filas; `99.440` pedidos únicos).
- **Clave primaria:** compuesta `(order_id, payment_sequential)`.
- **Clave foránea:** `order_id` → `olist_orders_dataset(order_id)`.
- **Campos principales:** `payment_type` (`credit_card`, `boleto`, `voucher`, `debit_card`, `not_defined`), `payment_installments`, `payment_value` (`DECIMAL(10,2)`).
- **Valores faltantes:** ninguno.
- **Riesgo de duplicación:** un pedido puede tener varios registros de pago (especialmente vouchers). Usar `COUNT(DISTINCT order_id)` para contar pedidos y agregar por `order_id` antes de unir con `orders`.

### `olist_order_reviews_dataset`
- **Grano:** 1 fila por registro de reseña (`99.224` filas; `98.673` pedidos únicos; `98.410` `review_id` únicos).
- **Clave primaria en MySQL:** `review_row_id` (`INT AUTO_INCREMENT`) debido a **814 `review_id` duplicados** en el CSV original (`(order_id, review_id)` no presenta duplicados).
- **Clave foránea:** `order_id` → `olist_orders_dataset(order_id)`.
- **Campos principales:** `review_id`, `review_score` (`1`–`5`), `review_comment_title`, `review_comment_message`, `review_creation_date`, `review_answer_timestamp`.
- **Valores faltantes relevantes:** `review_comment_title` (`87.656`, `88,34%`), `review_comment_message` (`58.247`, `58,70%`).
- **Riesgo de duplicación:** algunos pedidos tienen más de una reseña; promediar `review_score` por `order_id` antes de unir al dataset consolidado.

### `olist_geolocation_dataset`
- **Grano:** 1 fila por coordenada asociada a prefijo postal (`1.000.163` filas; `19.015` prefijos únicos).
- **Relación:** sin `FOREIGN KEY` física; se une analíticamente mediante `geolocation_zip_code_prefix`.
- **Campos:** `geolocation_zip_code_prefix` (`CHAR(5)`), `geolocation_lat`, `geolocation_lng`, `geolocation_city`, `geolocation_state`.
- **Valores faltantes:** ninguno.

### `product_category_name_translation`
- **Grano:** 1 fila por categoría en portugués (`71` filas).
- **Clave primaria:** `product_category_name`.
- **Relación:** sin `FOREIGN KEY` física por correspondencia incompleta con `products`; se une mediante `LEFT JOIN`.
- **Campos:** `product_category_name`, `product_category_name_english`.

---

## 2. Dataset analítico consolidado (`data/exports/olist_orders_consolidated.csv`)

Generado por `python/build_consolidated_dataset.py` replicando `sql/05_consolidated_order_dataset.sql`.

- **Grano:** exactamente **1 fila por `order_id`** (`99.441` filas).
- **Columnas de la consulta SQL (19):** `order_id`, `customer_id`, `customer_unique_id`, `order_status`, `order_purchase_timestamp`, `order_approved_at`, `order_delivered_carrier_date`, `order_delivered_customer_date`, `order_estimated_delivery_date`, `ventas_productos`, `flete`, `valor_total_pedido`, `cantidad_items`, `valor_pagado`, `cantidad_registros_pago`, `calificacion_promedio`, `cantidad_resenas`, `entrega_tardia`, `dias_desde_compra_hasta_entrega`.
- **Columnas de enriquecimiento para Python y Power BI (6):**
  - `customer_zip_code_prefix` (`str`, 5 dígitos con ceros iniciales).
  - `customer_city`, `customer_state`.
  - `dias_entrega_exactos` (diferencia continua en días entre compra y entrega).
  - `diferencia_dias_vs_estimada` (`DATEDIFF` entre fecha real y estimada; negativo = anticipado).
  - `mes_compra` (`YYYY-MM`).
