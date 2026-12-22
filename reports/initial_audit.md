# Auditoría inicial

Auditoría inicial sobre los datos originales en `data/raw/` (el flujo principal se consolidó posteriormente en MySQL: `olist_ecommerce`).

## Estado de los pedidos

| Estado | Pedidos |
|---|---:|
| `delivered` | 96,478 |
| `shipped` | 1,107 |
| `canceled` | 625 |
| `unavailable` | 609 |
| `invoiced` | 314 |
| `processing` | 301 |
| `created` | 5 |
| `approved` | 2 |

## Fechas observadas

| first_purchase      | last_purchase       | first_delivery      | last_delivery       |
|:--------------------|:--------------------|:--------------------|:--------------------|
| 2016-09-04 21:15:19 | 2018-10-17 17:30:18 | 2016-10-11 13:46:32 | 2018-10-17 13:22:46 |

## Conteos para validar uniones

|   orders |   item_orders |   payment_orders |   review_orders |   customer_rows |   unique_customers |
|---------:|--------------:|-----------------:|----------------:|----------------:|-------------------:|
|    99441 |         98666 |            99440 |           98673 |           99441 |              96096 |

## Observación inicial

La documentación pública describe pedidos entre 2016 y 2018. La auditoría debe revisar los valores extremos de fechas de entrega y de envío antes de utilizarlos en métricas de tiempo, porque pueden existir registros operativos posteriores al periodo principal de compras.