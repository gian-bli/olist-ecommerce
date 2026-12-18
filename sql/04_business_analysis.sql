USE olist_ecommerce;

/*
Pregunta 1: ¿Cómo evolucionaron los pedidos y las ventas por mes?

Definición inicial:
- pedidos: cantidad de order_id con información de artículos.
- ventas_productos: suma del precio de los artículos.
- flete: suma del costo de envío.
- valor_total_articulos_flete: precio + flete.

La subconsulta agrupa primero por pedido para evitar duplicaciones.
*/
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS mes,
    COUNT(*) AS pedidos,
    ROUND(SUM(x.ventas_productos), 2) AS ventas_productos,
    ROUND(SUM(x.flete), 2) AS flete,
    ROUND(SUM(x.valor_total_articulos_flete), 2) AS valor_total_articulos_flete,
    ROUND(AVG(x.valor_total_articulos_flete), 2) AS ticket_promedio
FROM olist_orders_dataset o
JOIN (
    SELECT
        order_id,
        SUM(price) AS ventas_productos,
        SUM(freight_value) AS flete,
        SUM(price + freight_value) AS valor_total_articulos_flete
    FROM olist_order_items_dataset
    GROUP BY order_id
) x ON o.order_id = x.order_id
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY mes;

/* Pregunta 2: ¿Qué categorías concentran más valor de artículos? */
SELECT
    COALESCE(NULLIF(p.product_category_name, ''), 'sin_categoria') AS categoria,
    COUNT(DISTINCT oi.order_id) AS pedidos,
    COUNT(*) AS lineas_de_producto,
    ROUND(SUM(oi.price), 2) AS ventas_productos,
    ROUND(SUM(oi.freight_value), 2) AS flete
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p ON oi.product_id = p.product_id
GROUP BY COALESCE(NULLIF(p.product_category_name, ''), 'sin_categoria')
ORDER BY ventas_productos DESC;

/* Pregunta 3: ¿Cómo se distribuyen los pedidos por estado? */
SELECT
    order_status,
    COUNT(*) AS pedidos,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS porcentaje_pedidos
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY pedidos DESC;

/*
Pregunta 4: ¿Cuánto tardan las entregas y qué proporción llega tarde?
Solo se incluyen pedidos entregados con fecha real y estimada completas.
*/
SELECT
    COUNT(*) AS pedidos_entregados_con_fechas,
    ROUND(AVG(TIMESTAMPDIFF(HOUR, order_purchase_timestamp, order_delivered_customer_date) / 24), 2) AS dias_promedio_entrega,
    ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_estimated_delivery_date)), 2) AS diferencia_promedio_dias_vs_estimada,
    SUM(order_delivered_customer_date > order_estimated_delivery_date) AS entregas_tardias,
    ROUND(100 * SUM(order_delivered_customer_date > order_estimated_delivery_date) / COUNT(*), 2) AS porcentaje_entregas_tardias
FROM olist_orders_dataset
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;

/*
Pregunta 5: ¿Cómo se relacionan los retrasos con la calificación de los clientes?
Las reseñas se agregan primero por order_id para no sobreponderar pedidos con varias reseñas.
*/
WITH resenas_por_pedido AS (
    SELECT
        order_id,
        AVG(review_score) AS calificacion_promedio
    FROM olist_order_reviews_dataset
    GROUP BY order_id
)
SELECT
    CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'tardia'
        ELSE 'a_tiempo_o_anticipada'
    END AS estado_entrega,
    COUNT(*) AS pedidos,
    ROUND(AVG(r.calificacion_promedio), 2) AS calificacion_promedio,
    ROUND(100 * SUM(r.calificacion_promedio <= 2) / COUNT(*), 2) AS porcentaje_calificacion_baja
FROM olist_orders_dataset o
JOIN resenas_por_pedido r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY estado_entrega
ORDER BY estado_entrega;

/*
Pregunta 6: ¿Cuál es la tasa observada de recompra?
6a. Todos los estados; 6b. Solo pedidos entregados (sensibilidad).
*/
SELECT
    'todos_los_estados' AS alcance,
    COUNT(*) AS clientes_unicos,
    SUM(numero_pedidos = 1) AS clientes_una_compra,
    SUM(numero_pedidos > 1) AS clientes_recurrentes,
    ROUND(100 * SUM(numero_pedidos > 1) / COUNT(*), 2) AS tasa_recompra_pct,
    ROUND(AVG(numero_pedidos), 2) AS promedio_pedidos_por_cliente
FROM (
    SELECT c.customer_unique_id, COUNT(*) AS numero_pedidos
    FROM olist_orders_dataset o
    JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
) t
UNION ALL
SELECT
    'solo_entregados' AS alcance,
    COUNT(*) AS clientes_unicos,
    SUM(numero_pedidos = 1) AS clientes_una_compra,
    SUM(numero_pedidos > 1) AS clientes_recurrentes,
    ROUND(100 * SUM(numero_pedidos > 1) / COUNT(*), 2) AS tasa_recompra_pct,
    ROUND(AVG(numero_pedidos), 2) AS promedio_pedidos_por_cliente
FROM (
    SELECT c.customer_unique_id, COUNT(*) AS numero_pedidos
    FROM olist_orders_dataset o
    JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) t;

/*
Pregunta 7: ¿Qué métodos de pago se utilizan y qué valor representan?
Se distingue entre registros_pago (filas) y pedidos (COUNT DISTINCT order_id).
*/
WITH totales_pago AS (
    SELECT
        COUNT(DISTINCT order_id) AS total_pedidos_con_pago,
        SUM(payment_value) AS valor_total_pagado
    FROM olist_order_payments_dataset
)
SELECT
    p.payment_type,
    COUNT(*) AS registros_pago,
    COUNT(DISTINCT p.order_id) AS pedidos,
    ROUND(100 * COUNT(DISTINCT p.order_id) / t.total_pedidos_con_pago, 2) AS porcentaje_pedidos,
    ROUND(SUM(p.payment_value), 2) AS valor_pagado,
    ROUND(100 * SUM(p.payment_value) / t.valor_total_pagado, 2) AS porcentaje_valor,
    ROUND(AVG(p.payment_installments), 2) AS cuotas_promedio,
    ROUND(AVG(p.payment_value), 2) AS valor_promedio_registro
FROM olist_order_payments_dataset p
CROSS JOIN totales_pago t
GROUP BY p.payment_type, t.total_pedidos_con_pago, t.valor_total_pagado
ORDER BY valor_pagado DESC;

/* Pregunta 8: ¿Qué vendedores concentran mayor valor de productos vendido? (Top 20) */
SELECT
    oi.seller_id,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS pedidos,
    COUNT(*) AS lineas_de_producto,
    ROUND(SUM(oi.price), 2) AS ventas_productos,
    ROUND(SUM(oi.freight_value), 2) AS flete,
    ROUND(SUM(oi.price) / COUNT(DISTINCT oi.order_id), 2) AS valor_promedio_por_pedido
FROM olist_order_items_dataset oi
JOIN olist_sellers_dataset s ON oi.seller_id = s.seller_id
GROUP BY oi.seller_id, s.seller_state
ORDER BY ventas_productos DESC
LIMIT 20;

/*
Pregunta 9: ¿Qué vendedores presentan mayor proporción de entregas tardías?
Se deduplica (order_id, seller_id) antes de contar entregas tardías para evitar inflar
el numerador cuando un pedido contiene varios artículos del mismo vendedor.
Filtro: vendedores con al menos 100 pedidos entregados con fechas completas.
*/
WITH vendedor_pedido AS (
    SELECT DISTINCT
        order_id,
        seller_id
    FROM olist_order_items_dataset
)
SELECT
    vp.seller_id,
    COUNT(*) AS pedidos_entregados,
    SUM(o.order_delivered_customer_date > o.order_estimated_delivery_date) AS entregas_tardias,
    ROUND(100 * SUM(o.order_delivered_customer_date > o.order_estimated_delivery_date) / COUNT(*), 2) AS porcentaje_entregas_tardias
FROM vendedor_pedido vp
JOIN olist_orders_dataset o ON vp.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY vp.seller_id
HAVING COUNT(*) >= 100
ORDER BY porcentaje_entregas_tardias DESC;
