# Hallazgo 9: puntualidad por vendedor

## Resultado

La consulta comparó vendedores con al menos 100 pedidos y calculó el porcentaje de pedidos entregados después de la fecha estimada.

El vendedor `06a2c3af7b3aee5d69171b0e14f0ee87` tiene el porcentaje más alto del resultado: 24,42%, con 95 entregas tardías sobre 389 pedidos entregados. Otros vendedores superan el 20%, como `88460e8ebdecbfecb5f9601833981930` con 23,98% y `2c9e548be18521d1c43cde1c582c6de8` con 23,39%.

Entre vendedores de gran volumen, el resultado es más útil porque hay más observaciones. Por ejemplo, `4869f7a5dfa277a7dca6462dcf3b52b2` tiene 1.124 pedidos entregados y 11,83% de entregas tardías; `4a3ca9315b744ce9f8e9374361493884` tiene 1.772 pedidos entregados y 12,08%; y `1f50f920176fa81dab994f9023523100` tiene 1.399 pedidos entregados y 13,01%.

El promedio general observado anteriormente fue 8,11%, por lo que esos vendedores de alto volumen se encuentran por encima del promedio general.

## Interpretación

Existe variación importante entre vendedores. Algunos tienen porcentajes altos de retraso y podrían requerir revisión logística. Sin embargo, el ranking no debe utilizarse como una acusación ni como una evaluación definitiva: los identificadores están anonimizados y no se controlaron categoría, destino, distancia, peso o tipo de producto.

El filtro de al menos 100 pedidos reduce la inestabilidad de vendedores con pocas observaciones, pero no elimina toda la incertidumbre. También conviene presentar cantidad de pedidos junto al porcentaje; un porcentaje alto basado en 100 pedidos no tiene el mismo peso que uno basado en 1.800.

## Limitación de la atribución

Si un pedido contiene artículos de varios vendedores, la fecha de entrega del pedido se atribuye a cada vendedor que participó en él. Por eso esta métrica representa una señal operativa por vendedor, pero no prueba que el vendedor haya causado individualmente el retraso.

## Conclusión para el portafolio

> El porcentaje de entregas tardías varía considerablemente entre vendedores. Algunos superan el 20%, mientras que varios vendedores de alto volumen se ubican entre 11% y 13%, por encima del promedio general de 8,11%. Para tomar decisiones sería necesario controlar por categoría, destino y características del pedido.
