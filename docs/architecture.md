# Arquitectura del proyecto de análisis

## Flujo general

```text
CSV públicos de Olist
        │
        ▼
Ingesta en MySQL
        │
        ▼
Validación de filas, tipos y relaciones
        │
        ▼
Transformaciones SQL y dataset consolidado a nivel pedido
        │
        ├──► Python: perfilado, análisis exploratorio y visualizaciones
        │
        └──► Power BI: modelo semántico y dashboard ejecutivo
                         │
                         ▼
                 Hallazgos y recomendaciones
```

## Capas de datos

### Capa raw

Contiene los nueve CSV originales. Se conservan sin modificar para permitir reproducibilidad y trazabilidad.

### Capa staging

MySQL recibe los CSV en tablas de trabajo. Las tablas `reviews_staging` y cualquier otra tabla temporal se utilizan para controlar problemas de formato antes de insertar datos en las tablas finales.

### Capa integrada

Las nueve tablas principales se relacionan mediante sus identificadores. Se validan conteos, duplicados, valores faltantes y claves de unión.

### Capa analítica

Se crean consultas y vistas agregadas. El dataset principal para Python y Power BI tendrá una fila por `order_id`, con importes de productos, flete, pagos, reseñas, variables de entrega y datos del cliente.

### Capa de consumo

Python se utilizará para exploración y visualización analítica. Power BI se utilizará para comunicar indicadores y hallazgos a un usuario de negocio.

## Decisiones importantes

- Los importes de artículos, pagos y reseñas se agregan primero por pedido antes de unir tablas.
- `COUNT(DISTINCT order_id)` se utiliza cuando la métrica representa pedidos y no filas de detalle.
- Los CSV originales no se modifican.
- Los archivos con saltos de línea internos se transforman en copias compatibles dentro de `data/processed/`.
- No se calculará utilidad porque el conjunto no contiene costos completos, comisiones ni márgenes.
