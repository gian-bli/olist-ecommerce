# Hallazgo 7: métodos de pago

## Resultado

La tarjeta de crédito concentra 76.505 pedidos y 12.542.084,19 de valor pagado. Representa aproximadamente 76,94% de los pedidos con pago y 78,34% del valor total pagado. El promedio de cuotas para este método es 3,51.

`boleto` es el segundo método por importancia, con 19.784 pedidos y 2.869.361,27 de valor pagado. Representa 19,90% de los pedidos y 17,92% del valor. Su promedio es de una cuota.

Los vouchers aparecen en 3.866 pedidos distintos, aunque hay 5.775 registros de pago. Esta diferencia confirma que algunos pedidos tienen más de un registro de pago. El valor promedio del pago con voucher es 65,70.

Las tarjetas de débito representan 1,54% de los pedidos y 1,36% del valor. `not_defined` tiene solo tres registros y valor cero, por lo que no es relevante para la conclusión.

## Interpretación

La tarjeta de crédito es el medio dominante tanto en cantidad de pedidos como en valor pagado. El promedio de 3,51 cuotas puede ser relevante para entender el comportamiento de compra, aunque no demuestra por sí mismo que las cuotas impulsen las ventas.

La diferencia entre registros de pago y pedidos es metodológicamente importante: no se debe contar filas como si cada una representara un pedido. Para métricas de pedidos se utiliza `COUNT(DISTINCT order_id)`.

## Conclusión para el portafolio

> La tarjeta de crédito concentra aproximadamente el 77% de los pedidos con pago y el 78% del valor pagado. El boleto representa cerca del 20% de los pedidos. También se observó que algunos pedidos tienen varios registros de pago, por lo que el análisis distingue correctamente entre transacciones de pago y pedidos.
