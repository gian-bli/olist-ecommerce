# Hallazgo 3: estados de los pedidos

## Resultado

La tabla contiene 99.441 pedidos. De ellos, 96.478 aparecen como entregados, equivalentes al 97,02%.

Los estados restantes son: 1.107 enviados, 625 cancelados, 609 no disponibles, 314 facturados, 301 en procesamiento, 5 creados y 2 aprobados.

## Interpretación

La mayoría de los pedidos terminó en estado `delivered`, lo que indica una alta proporción de pedidos completados en el conjunto de datos. Los estados que todavía no llegaron a entrega suman 2.963 pedidos, aproximadamente el 2,98% del total.

No debemos llamar a ese 97,02% una tasa de éxito operacional definitiva sin revisar las fechas y la calidad de cada registro. Tampoco significa que todos los pedidos entregados hayan satisfecho al cliente: la satisfacción se analizará con `review_score`.

Los pedidos `canceled` y `unavailable` deben separarse de los pedidos entregados cuando se calculen métricas de entrega, tiempo de envío o satisfacción.

## Conclusión para el portafolio

> El 97,02% de los pedidos del conjunto figura como entregado. El 2,98% restante se encuentra en estados como enviado, cancelado, no disponible o en proceso. Esta clasificación será importante para no mezclar pedidos incompletos con pedidos entregados al analizar logística y satisfacción.
