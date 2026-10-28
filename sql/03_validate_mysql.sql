USE olist_ecommerce;

-- 1. Conteo de filas por tabla.
SELECT 'orders' AS tabla, COUNT(*) AS filas FROM olist_orders_dataset
UNION ALL SELECT 'customers', COUNT(*) FROM olist_customers_dataset
UNION ALL SELECT 'order_items', COUNT(*) FROM olist_order_items_dataset
UNION ALL SELECT 'products', COUNT(*) FROM olist_products_dataset
UNION ALL SELECT 'sellers', COUNT(*) FROM olist_sellers_dataset
UNION ALL SELECT 'payments', COUNT(*) FROM olist_order_payments_dataset
UNION ALL SELECT 'reviews', COUNT(*) FROM olist_order_reviews_dataset
UNION ALL SELECT 'geolocation', COUNT(*) FROM olist_geolocation_dataset
UNION ALL SELECT 'category_translation', COUNT(*) FROM product_category_name_translation;

-- 2. Estados de los pedidos.
SELECT order_status, COUNT(*) AS pedidos
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY pedidos DESC;

-- 3. Pedidos con y sin información relacionada.
SELECT
    COUNT(*) AS total_pedidos,
    COUNT(DISTINCT oi.order_id) AS pedidos_con_items,
    COUNT(DISTINCT op.order_id) AS pedidos_con_pagos,
    COUNT(DISTINCT r.order_id) AS pedidos_con_resenas
FROM olist_orders_dataset o
LEFT JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
LEFT JOIN olist_order_payments_dataset op ON o.order_id = op.order_id
LEFT JOIN olist_order_reviews_dataset r ON o.order_id = r.order_id;

-- 4. Recompra: clientes únicos con más de un pedido.
SELECT
    COUNT(*) AS clientes_unicos,
    SUM(numero_pedidos > 1) AS clientes_con_recompra
FROM (
    SELECT c.customer_unique_id, COUNT(*) AS numero_pedidos
    FROM olist_orders_dataset o
    JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
) t;
