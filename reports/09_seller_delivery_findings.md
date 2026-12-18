# Hallazgo 9: puntualidad por vendedor

## Resultado

La consulta comparó vendedores con al menos 100 pedidos entregados (con fechas completas) y calculó el porcentaje de pedidos entregados después de la fecha estimada, **deduplicando primero `(order_id, seller_id)`** para contar una sola vez cada pedido por vendedor aunque contenga varios artículos.

El vendedor `06a2c3af7b3aee5d69171b0e14f0ee87` tiene el porcentaje más alto del resultado: 23,14%, con 90 entregas tardías sobre 389 pedidos entregados. Le siguen `1ca7077d890b907f89be8c954a02686a` con 22,22% (24/108), `88460e8ebdecbfecb5f9601833981930` con 19,51% (48/246), `e5a3438891c0bfdb9394643f95273d8e` con 18,52% (40/216) y `cd68562d3f44870c08922d380acae552` con 18,03% (22/122).

Entre vendedores de gran volumen, el resultado es más estable porque hay más observaciones. Por ejemplo, `4869f7a5dfa277a7dca6462dcf3b52b2` tiene 1.124 pedidos entregados y 11,57% de entregas tardías (130); `4a3ca9315b744ce9f8e9374361493884` tiene 1.772 pedidos entregados y 11,00% (195); y `1f50f920176fa81dab994f9023523100` tiene 1.399 pedidos entregados y 10,58% (148).

El promedio general observado anteriormente fue 8,11%, por lo que esos vendedores de alto volumen se encuentran por encima del promedio general.

> **Corrección metodológica aplicada:** una versión preliminar mezclaba líneas de artículo en el numerador con pedidos únicos en el denominador, lo que inflaba las tasas en pedidos multi-artículo (por ejemplo, 24,42% en lugar de 23,14% para `06a2c3af7b3aee5d69171b0e14f0ee87`). La consulta corregida en `sql/04_business_analysis.sql` usa una CTE `SELECT DISTINCT order_id, seller_id` antes de agregar.

## Interpretación

Existe variación importante entre vendedores. Algunos tienen porcentajes altos de retraso y podrían requerir revisión logística. Sin embargo, el ranking no debe utilizarse como una acusación ni como una evaluación definitiva: los identificadores están anonimizados y no se controlaron categoría, destino, distancia, peso o tipo de producto.

El filtro de al menos 100 pedidos reduce la inestabilidad de vendedores con pocas observaciones, pero no elimina toda la incertidumbre. También conviene presentar cantidad de pedidos junto al porcentaje; un porcentaje alto basado en 100 pedidos no tiene el mismo peso que uno basado en 1.800.

## Limitación de la atribución

Si un pedido contiene artículos de varios vendedores, la fecha de entrega del pedido se atribuye a cada vendedor que participó en él. Por eso esta métrica representa una señal operativa por vendedor, pero no prueba que el vendedor haya causado individualmente el retraso.

## Conclusión para el portafolio

> El porcentaje de entregas tardías varía considerablemente entre vendedores. Algunos superan el 20%, mientras que varios vendedores de alto volumen se ubican aproximadamente entre 10,6% y 11,6%, por encima del promedio general de 8,11%. Para tomar decisiones sería necesario controlar por categoría, destino y características del pedido.
