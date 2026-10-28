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
