# Hallazgo 4: desempeño de entregas

## Resultado

Se analizaron 96.470 pedidos entregados con fechas completas. El tiempo promedio desde la compra hasta la entrega fue de 12,54 días.

Se identificaron 7.826 entregas posteriores a la fecha estimada, equivalentes al 8,11% de los pedidos analizados.

La diferencia promedio entre la fecha real y la fecha estimada fue de -11,88 días. El valor negativo indica que, en promedio, los pedidos llegaron antes de la fecha estimada. Esta cifra combina entregas anticipadas y tardías, por lo que no debe interpretarse como que las entregas tardías fueron 11,88 días adelantadas.

## Consideraciones de calidad

Hay 96.478 pedidos con estado `delivered`, pero la consulta analiza 96.470 porque 8 pedidos no tienen completas las fechas necesarias. Esos registros deben excluirse de métricas de tiempo, pero documentarse como valores faltantes.

Nota metodológica: el promedio de `12,54` días proviene de `TIMESTAMPDIFF(HOUR, compra, entrega) / 24` y `-11,88` días proviene de `DATEDIFF(entrega, estimada)` en MySQL. Al usar diferencias continuas exactas en segundos (Python), los promedios son `12,56` días y `-11,18` días respectivamente; la tasa de entregas tardías (`8,11%`, 7.826 pedidos) no cambia porque compara `order_delivered_customer_date > order_estimated_delivery_date`.

## Conclusión preliminar

> En los pedidos entregados con fechas completas, el tiempo promedio desde la compra hasta la entrega fue de 12,54 días. El 8,11% llegó después de la fecha estimada, mientras que el promedio general de diferencia fue de 11,88 días antes de lo prometido. Para comprender el impacto de los retrasos, el siguiente paso es comparar las calificaciones de los pedidos tardíos frente a los entregados a tiempo.
