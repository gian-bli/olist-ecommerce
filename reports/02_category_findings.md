# Hallazgo 2: ventas y volumen por categoría

## Ranking principal por valor de artículos

| Categoría | Pedidos | Líneas de producto | Ventas de productos | Flete | Ticket promedio por pedido | % flete / ventas |
|---|---:|---:|---:|---:|---:|---:|
| `beleza_saude` | 8.836 | 9.670 | 1.258.681,34 | 182.566,73 | 142,45 | 14,50% |
| `relogios_presentes` | 5.624 | 5.991 | 1.205.005,68 | 100.535,93 | 214,26 | 8,34% |
| `cama_mesa_banho` | 9.417 | 11.115 | 1.036.988,68 | 204.693,04 | 110,12 | 19,74% |
| `esporte_lazer` | 7.720 | 8.641 | 988.048,97 | 168.607,51 | 127,99 | 17,06% |
| `informatica_acessorios` | 6.689 | 7.827 | 911.954,32 | 147.318,08 | 136,34 | 16,15% |

- `beleza_saude` lidera en valor de artículos vendidos (1.258.681,34), seguida muy de cerca por `relogios_presentes` (1.205.005,68).
- `cama_mesa_banho` lidera en cantidad de pedidos únicos (9.417) y líneas de producto (11.115), aunque ocupa el tercer lugar en valor vendido.

## Hallazgo adicional: ticket y flete por categoría

- `pcs` tiene un valor promedio por pedido de 1.231,84, muy por encima del resto. Sin embargo, solo cuenta con 181 pedidos, por lo que debe tratarse como una categoría de alto ticket y bajo volumen.
- `eletrodomesticos_2`, `agro_industria_e_comercio` e `instrumentos_musicais` también presentan tickets promedio altos, aunque con volúmenes moderados.
- `relogios_presentes` combina un ticket promedio alto, 214,26, con 5.624 pedidos. Es una categoría atractiva tanto por valor como por escala.
- `beleza_saude` y `cama_mesa_banho` son importantes por volumen, pero su valor promedio por pedido es mucho menor: 142,45 y 110,12, respectivamente.
- Las categorías de muebles muestran porcentajes de flete elevados: `moveis_sala` alcanza 26,07%, `moveis_cozinha_area_de_servico_jantar_e_jardim` 25,90% y `moveis_escritorio` 25,03%. Esto puede indicar un problema de logística o una característica normal de productos voluminosos.
- `pcs` presenta solo 4,41% de flete sobre ventas, pero su resultado debe interpretarse con cuidado porque el número de pedidos es reducido.

La lectura recomendada es segmentar las categorías en cuatro grupos: alto volumen y alto ticket, alto volumen y bajo ticket, bajo volumen y alto ticket, y bajo volumen y bajo ticket. Así se evita decidir únicamente por la categoría con más ventas totales.
