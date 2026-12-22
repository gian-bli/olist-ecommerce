# Alcance del proyecto

## Tipo de proyecto

Proyecto personal de análisis basado en datos públicos. No representa un encargo real de Olist ni afirma que las recomendaciones hayan sido implementadas por una empresa.

## Unidad de análisis

La unidad principal será el pedido (`order_id`). Algunas preguntas requerirán cambiar la unidad de análisis a línea de pedido, cliente único, producto o reseña.

## Métricas iniciales

- Facturación o valor de productos y flete; no se llamará ganancia porque el conjunto no contiene costos completos ni margen.
- Número de pedidos.
- Número de clientes únicos.
- Ticket promedio.
- Tasa de recompra.
- Tiempo de entrega.
- Tasa de entrega tardía.
- Calificación promedio y distribución de reseñas.

## Decisiones metodológicas pendientes de validar

- Definir si las ventas se medirán con el precio de artículos, con precio más flete o con el valor total pagado.
- Excluir o separar pedidos cancelados y no entregados cuando se analice satisfacción o entrega.
- Evitar duplicar el valor de un pedido al unirlo directamente con múltiples líneas de producto, pagos o reseñas.
- Tratar los valores faltantes según el significado de cada columna, no rellenarlos automáticamente.

## Entregables

1. Notebook de exploración y limpieza.
2. Base MySQL (`olist_ecommerce`), modelo EER y consultas SQL documentadas.
3. Dataset procesado para visualización.
4. Dashboard ejecutivo.
5. Informe breve con hallazgos, recomendaciones y limitaciones.
