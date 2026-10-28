USE olist_ecommerce;

/*
Dataset final a nivel pedido.

Regla principal: cada tabla de detalle se agrega primero por order_id.
Así evitamos multiplicar ventas cuando un pedido tiene varios artículos y
más de una reseña.
*/

WITH items_por_pedido AS (
    SELECT
        order_id,
        SUM(price) AS ventas_productos,
        SUM(freight_value) AS flete,
        SUM(price + freight_value) AS valor_total_pedido,
        COUNT(*) AS cantidad_items
    FROM olist_order_items_dataset
    GROUP BY order_id
),
resenas_por_pedido AS (
    SELECT
        order_id,
        AVG(review_score) AS calificacion_promedio,
        COUNT(*) AS cantidad_resenas
    FROM olist_order_reviews_dataset
    GROUP BY order_id
),
pagos_por_pedido AS (
    SELECT
        order_id,
        SUM(payment_value) AS valor_pagado,
        COUNT(*) AS cantidad_registros_pago
    FROM olist_order_payments_dataset
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    i.ventas_productos,
    i.flete,
    i.valor_total_pedido,
    i.cantidad_items,
    p.valor_pagado,
    p.cantidad_registros_pago,
    r.calificacion_promedio,
    r.cantidad_resenas,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
         AND o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 1
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
            THEN 0
        ELSE NULL
    END AS entrega_tardia,
    CASE
        WHEN o.order_status = 'delivered'
         AND o.order_delivered_customer_date IS NOT NULL
         AND o.order_purchase_timestamp IS NOT NULL
            THEN TIMESTAMPDIFF(
                DAY,
                o.order_purchase_timestamp,
                o.order_delivered_customer_date
            )
        ELSE NULL
    END AS dias_desde_compra_hasta_entrega
FROM olist_orders_dataset o
LEFT JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
LEFT JOIN items_por_pedido i
    ON o.order_id = i.order_id
LEFT JOIN pagos_por_pedido p
    ON o.order_id = p.order_id
LEFT JOIN resenas_por_pedido r
    ON o.order_id = r.order_id;

/* Validaciones de la consulta consolidada. */
WITH items_por_pedido AS (
    SELECT order_id, SUM(price) AS ventas_productos
    FROM olist_order_items_dataset
    GROUP BY order_id
)
SELECT
    COUNT(*) AS filas,
    COUNT(DISTINCT o.order_id) AS pedidos_unicos,
    SUM(i.ventas_productos IS NOT NULL) AS pedidos_con_items
FROM olist_orders_dataset o
LEFT JOIN items_por_pedido i ON o.order_id = i.order_id;
