

## Hallazgo adicional: ticket y flete por categoría

- `pcs` tiene un valor promedio por pedido de 1.231,84, muy por encima del resto. Sin embargo, solo cuenta con 181 pedidos, por lo que debe tratarse como una categoría de alto ticket y bajo volumen.
- `eletrodomesticos_2`, `agro_industria_e_comercio` e `instrumentos_musicais` también presentan tickets promedio altos, aunque con volúmenes moderados.
- `relogios_presentes` combina un ticket promedio alto, 214,26, con 5.624 pedidos. Es una categoría atractiva tanto por valor como por escala.
- `beleza_saude` y `cama_mesa_banho` son importantes por volumen, pero su valor promedio por pedido es mucho menor: 142,45 y 110,12, respectivamente.
- Las categorías de muebles muestran porcentajes de flete elevados: `moveis_sala` alcanza 26,07%, `moveis_cozinha_area_de_servico_jantar_e_jardim` 25,90% y `moveis_escritorio` 25,03%. Esto puede indicar un problema de logística o una característica normal de productos voluminosos.
- `pcs` presenta solo 4,41% de flete sobre ventas, pero su resultado debe interpretarse con cuidado porque el número de pedidos es reducido.

La lectura recomendada es segmentar las categorías en cuatro grupos: alto volumen y alto ticket, alto volumen y bajo ticket, bajo volumen y alto ticket, y bajo volumen y bajo ticket. Así se evita decidir únicamente por la categoría con más ventas totales.
