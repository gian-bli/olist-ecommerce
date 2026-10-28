# Hallazgo 1: evolución mensual de pedidos y ventas

## Alcance de la consulta

La consulta agrupa primero el valor de los artículos y el flete por `order_id`. Después relaciona ese resultado con la fecha de compra del pedido. Así se evita duplicar importes cuando un pedido contiene varias líneas de productos.

En este primer indicador, “ventas” significa el valor de los artículos (`price`) y no utilidad. `valor_total_articulos_flete` suma el precio de los artículos y el costo de envío.

## Observaciones

- La actividad comienza con pocos pedidos en septiembre y octubre de 2016. Diciembre de 2016 tiene solo un pedido con artículos.
- Durante 2017 hay una tendencia general de crecimiento, aunque existen retrocesos puntuales en abril y junio frente al mes anterior.
- Noviembre de 2017 es el máximo del periodo observado, con 7.451 pedidos y 1.179.143,77 de valor de artículos más flete.
- Enero de 2018 registra 7.220 pedidos, pero marzo y abril vuelven a crecer en valor. Abril de 2018 alcanza 1.159.698,04.
- El ticket promedio no aumenta de manera sostenida: varía aproximadamente entre 147 y 184. El crecimiento del valor total proviene principalmente de un mayor volumen de pedidos.
- Septiembre de 2018 aparece con un solo pedido porque el conjunto de datos tiene una cobertura incompleta en ese extremo. No se debe interpretar como una caída real del negocio.

## Limitaciones

La consulta solo incluye pedidos que tienen líneas en `olist_order_items_dataset`. Por eso no representa automáticamente los 99.441 pedidos de la tabla de pedidos. Para comparar ventas, esta decisión es razonable porque un pedido sin líneas no tiene artículos cuyo valor se pueda sumar, pero debe quedar documentada.

## Redacción para entrevista

> Analicé la evolución mensual agrupando primero el importe por pedido para evitar duplicaciones. Observé un crecimiento general durante 2017 y el mayor pico en noviembre de 2017, con 7.451 pedidos. El ticket promedio se mantuvo relativamente estable, por lo que el aumento de ventas parece estar explicado principalmente por un mayor volumen de pedidos y no por un incremento sostenido del valor promedio de cada compra.
