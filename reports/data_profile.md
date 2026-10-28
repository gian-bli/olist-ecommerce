# Perfil inicial de los datos

Este informe se generó automáticamente desde los CSV originales.

## `olist_customers_dataset.csv`

Filas: **99,441**  
Columnas: **5**

| Columna | Tipo detectado | Valores no nulos | Valores únicos |
|---|---:|---:|---:|
| `customer_id` | `str` | 99,441 | 99,441 |
| `customer_unique_id` | `str` | 99,441 | 96,096 |
| `customer_zip_code_prefix` | `int64` | 99,441 | 14,994 |
| `customer_city` | `str` | 99,441 | 4,119 |
| `customer_state` | `str` | 99,441 | 27 |

### Valores faltantes

No se detectaron valores faltantes.

## `olist_geolocation_dataset.csv`

Filas: **1,000,163**  
Columnas: **5**

| Columna | Tipo detectado | Valores no nulos | Valores únicos |
|---|---:|---:|---:|
| `geolocation_zip_code_prefix` | `int64` | 1,000,163 | 19,015 |
| `geolocation_lat` | `float64` | 1,000,163 | 717,360 |
| `geolocation_lng` | `float64` | 1,000,163 | 717,613 |
| `geolocation_city` | `str` | 1,000,163 | 8,011 |
| `geolocation_state` | `str` | 1,000,163 | 27 |

### Valores faltantes

No se detectaron valores faltantes.

## `olist_order_items_dataset.csv`

Filas: **112,650**  
Columnas: **7**

| Columna | Tipo detectado | Valores no nulos | Valores únicos |
|---|---:|---:|---:|
| `order_id` | `str` | 112,650 | 98,666 |
| `order_item_id` | `int64` | 112,650 | 21 |
| `product_id` | `str` | 112,650 | 32,951 |
| `seller_id` | `str` | 112,650 | 3,095 |
| `shipping_limit_date` | `str` | 112,650 | 93,318 |
| `price` | `float64` | 112,650 | 5,968 |
| `freight_value` | `float64` | 112,650 | 6,999 |

### Valores faltantes

No se detectaron valores faltantes.

Rango de `shipping_limit_date`: 2016-09-19 00:15:34 a 2020-04-09 22:35:08.

## `olist_order_payments_dataset.csv`

Filas: **103,886**  
Columnas: **5**

| Columna | Tipo detectado | Valores no nulos | Valores únicos |
|---|---:|---:|---:|
| `order_id` | `str` | 103,886 | 99,440 |
| `payment_sequential` | `int64` | 103,886 | 29 |
| `payment_type` | `str` | 103,886 | 5 |
| `payment_installments` | `int64` | 103,886 | 24 |
| `payment_value` | `float64` | 103,886 | 29,077 |

### Valores faltantes

No se detectaron valores faltantes.

## `olist_order_reviews_dataset.csv`

Filas: **99,224**  
Columnas: **7**

| Columna | Tipo detectado | Valores no nulos | Valores únicos |
|---|---:|---:|---:|
| `review_id` | `str` | 99,224 | 98,410 |
| `order_id` | `str` | 99,224 | 98,673 |
| `review_score` | `int64` | 99,224 | 5 |
| `review_comment_title` | `str` | 11,568 | 4,527 |
| `review_comment_message` | `str` | 40,977 | 36,159 |
| `review_creation_date` | `str` | 99,224 | 636 |
| `review_answer_timestamp` | `str` | 99,224 | 98,248 |

### Valores faltantes

| Columna | Faltantes | Porcentaje |
|---|---:|---:|
| `review_comment_title` | 87,656 | 88.34% |
| `review_comment_message` | 58,247 | 58.70% |

Rango de `review_creation_date`: 2016-10-02 00:00:00 a 2018-08-31 00:00:00.

Rango de `review_answer_timestamp`: 2016-10-07 18:32:28 a 2018-10-29 12:27:35.

## `olist_orders_dataset.csv`

Filas: **99,441**  
Columnas: **8**

| Columna | Tipo detectado | Valores no nulos | Valores únicos |
|---|---:|---:|---:|
| `order_id` | `str` | 99,441 | 99,441 |
| `customer_id` | `str` | 99,441 | 99,441 |
| `order_status` | `str` | 99,441 | 8 |
| `order_purchase_timestamp` | `str` | 99,441 | 98,875 |
| `order_approved_at` | `str` | 99,281 | 90,733 |
| `order_delivered_carrier_date` | `str` | 97,658 | 81,018 |
| `order_delivered_customer_date` | `str` | 96,476 | 95,664 |
| `order_estimated_delivery_date` | `str` | 99,441 | 459 |

### Valores faltantes

| Columna | Faltantes | Porcentaje |
|---|---:|---:|
| `order_delivered_customer_date` | 2,965 | 2.98% |
| `order_delivered_carrier_date` | 1,783 | 1.79% |
| `order_approved_at` | 160 | 0.16% |

Rango de `order_purchase_timestamp`: 2016-09-04 21:15:19 a 2018-10-17 17:30:18.

Rango de `order_approved_at`: 2016-09-15 12:16:38 a 2018-09-03 17:40:06.

Rango de `order_delivered_carrier_date`: 2016-10-08 10:34:01 a 2018-09-11 19:48:28.

Rango de `order_delivered_customer_date`: 2016-10-11 13:46:32 a 2018-10-17 13:22:46.

Rango de `order_estimated_delivery_date`: 2016-09-30 00:00:00 a 2018-11-12 00:00:00.

## `olist_products_dataset.csv`

Filas: **32,951**  
Columnas: **9**

| Columna | Tipo detectado | Valores no nulos | Valores únicos |
|---|---:|---:|---:|
| `product_id` | `str` | 32,951 | 32,951 |
| `product_category_name` | `str` | 32,341 | 73 |
| `product_name_lenght` | `float64` | 32,341 | 66 |
| `product_description_lenght` | `float64` | 32,341 | 2,960 |
| `product_photos_qty` | `float64` | 32,341 | 19 |
| `product_weight_g` | `float64` | 32,949 | 2,204 |
| `product_length_cm` | `float64` | 32,949 | 99 |
| `product_height_cm` | `float64` | 32,949 | 102 |
| `product_width_cm` | `float64` | 32,949 | 95 |

### Valores faltantes

| Columna | Faltantes | Porcentaje |
|---|---:|---:|
| `product_category_name` | 610 | 1.85% |
| `product_description_lenght` | 610 | 1.85% |
| `product_name_lenght` | 610 | 1.85% |
| `product_photos_qty` | 610 | 1.85% |
| `product_weight_g` | 2 | 0.01% |
| `product_height_cm` | 2 | 0.01% |
| `product_length_cm` | 2 | 0.01% |
| `product_width_cm` | 2 | 0.01% |

## `olist_sellers_dataset.csv`

Filas: **3,095**  
Columnas: **4**

| Columna | Tipo detectado | Valores no nulos | Valores únicos |
|---|---:|---:|---:|
| `seller_id` | `str` | 3,095 | 3,095 |
| `seller_zip_code_prefix` | `int64` | 3,095 | 2,246 |
| `seller_city` | `str` | 3,095 | 611 |
| `seller_state` | `str` | 3,095 | 23 |

### Valores faltantes

No se detectaron valores faltantes.

## `product_category_name_translation.csv`

Filas: **71**  
Columnas: **2**

| Columna | Tipo detectado | Valores no nulos | Valores únicos |
|---|---:|---:|---:|
| `product_category_name` | `str` | 71 | 71 |
| `product_category_name_english` | `str` | 71 | 71 |

### Valores faltantes

No se detectaron valores faltantes.
