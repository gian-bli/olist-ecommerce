# Hallazgo 8: vendedores y valor vendido

## Resultado

La consulta muestra los 20 vendedores con mayor valor de productos vendido. El vendedor `4869f7a5dfa277a7dca6462dcf3b52b2`, ubicado en SP, lidera con 229.472,63 en ventas de productos y 1.132 pedidos. El segundo vendedor (`53243585a1d6dc2643021fd1853d8905`, ubicado en BA) registra 222.776,05 con solo 358 pedidos, por lo que su valor promedio por pedido es mucho mayor: 622,28.

Entre los 20 vendedores principales, 15 pertenecen al estado de São Paulo, 3 a Río de Janeiro, 1 a Bahía y 1 a Minas Gerais. Esto sugiere concentración geográfica entre los vendedores de mayor volumen, aunque no representa a todos los vendedores de la plataforma.

## Interpretación

El vendedor con más ventas no necesariamente tiene el mayor ticket promedio. Los vendedores con menor cantidad de pedidos pueden aparecer arriba en la métrica de valor promedio porque venden productos de mayor precio.

También existe una diferencia entre `pedidos` y `lineas_de_producto`. Cuando un pedido contiene varios artículos del mismo vendedor, las líneas pueden superar la cantidad de pedidos. Por eso ambas métricas son útiles y no deben confundirse.

El flete no equivale a costo o utilidad del vendedor. Solo representa el valor de envío registrado en los artículos. No se debe calcular rentabilidad sin información de costos, comisiones y márgenes.

## Siguiente validación

El ranking por ventas no basta para evaluar desempeño. El siguiente análisis debe comparar vendedores con un mínimo de pedidos y medir entregas tardías y calificaciones, evitando conclusiones basadas en vendedores con muy pocas observaciones.
