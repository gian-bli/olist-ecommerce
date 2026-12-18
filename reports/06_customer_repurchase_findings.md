# Hallazgo 6: recompra de clientes

## Resultado general (todos los estados)

Se agruparon los 99.441 pedidos por `customer_unique_id` (no por `customer_id`, que cambia en cada pedido).

| Alcance | Clientes únicos | Una sola compra | Clientes recurrentes (>1 pedido) | Tasa de recompra | Promedio de pedidos por cliente |
|---|---:|---:|---:|---:|---:|
| Todos los estados | 96.096 | 93.099 | 2.997 | 3,12% | 1,03 |
| Solo entregados | 93.358 | 90.557 | 2.801 | 3,00% | 1,03 |

La mayoría de los clientes (93.099) realizó una sola compra durante el periodo observado. Entre los recurrentes, 2.745 hicieron 2 pedidos, 203 hicieron 3 y solo un grupo muy pequeño superó los 4 pedidos.

## Sensibilidad usando solo pedidos entregados

Al filtrar `order_status = 'delivered'`, quedan 93.358 clientes únicos. De ellos, 90.557 realizaron una sola compra y 2.801 realizaron más de una compra. La tasa de recompra baja a 3,00% y el promedio es de 1,03 pedidos entregados por cliente.

La diferencia frente al cálculo con todos los estados es pequeña: 3,12% frente a 3,00%. Esto indica que los pedidos no entregados no cambian de manera importante la conclusión preliminar.
