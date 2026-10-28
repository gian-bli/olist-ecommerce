# Análisis SQL

Esta carpeta contiene los scripts SQL ejecutados en MySQL para construir, cargar, validar y analizar la base `olist_ecommerce`.

## Orden de ejecución

Los scripts deben ejecutarse en este orden:

1. `01_schema_mysql.sql`: crea la base, las nueve tablas, los índices y las seis relaciones mediante `FOREIGN KEY`.
2. `02_load_data_mysql.sql`: carga los CSV originales desde `data/raw/` y los archivos procesados cuando el formato lo requiere.
3. `03_validate_mysql.sql`: comprueba conteos, estados, registros relacionados y posibles inconsistencias.
4. `04_business_analysis.sql`: responde las preguntas principales del análisis comercial y operativo.
5. `05_consolidated_order_dataset.sql`: construye una consulta consolidada con una fila por pedido, evitando duplicaciones al unir artículos, pagos y reseñas.

## Preguntas de negocio

El script `04_business_analysis.sql` contiene consultas para responder:

1. ¿Cómo evolucionan los pedidos y las ventas por mes?
2. ¿Qué categorías concentran más valor de artículos?
3. ¿Cómo se distribuyen los pedidos por estado?
4. ¿Cuánto tardan las entregas y qué proporción llega tarde?
5. ¿Cómo se relacionan los retrasos con la calificación de los clientes?
6. ¿Cuál es la tasa observada de recompra?
7. ¿Qué métodos de pago se utilizan y qué valor representan?
8. ¿Qué vendedores concentran mayor valor de productos vendido?
9. ¿Qué vendedores presentan mayor proporción de entregas tardías?

## Convenciones técnicas

- Las métricas monetarias se calculan con `DECIMAL` y se redondean únicamente en la presentación.
- Las líneas de pedido se agregan por `order_id` antes de unirlas con la tabla de pedidos para evitar duplicar importes.
- Las relaciones con pagos y reseñas se agregan antes de construir el dataset consolidado cuando existe más de un registro por pedido.
- La relación con geolocalización se realiza mediante `zip_code_prefix` como `JOIN` analítico, no como `FOREIGN KEY`.
- Los resultados y definiciones metodológicas se documentan en `reports/` y se resumen en el README principal.

## Reproducibilidad

Las consultas no dependen de rutas personales salvo la carga de archivos en `02_load_data_mysql.sql`. Antes de ejecutar los scripts, hay que ajustar la ruta local de `data/raw/` en MySQL Workbench y confirmar que `local_infile` esté habilitado cuando corresponda.
