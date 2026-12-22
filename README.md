# Análisis de comercio electrónico brasileño con MySQL, Python y Power BI

Proyecto de análisis de datos que documenta un flujo completo sobre el **Brazilian E-Commerce Public Dataset by Olist**.

El objetivo es mostrar cómo convertir datos crudos en información útil para una tienda online: desde la ingesta y el modelado en MySQL hasta el análisis exploratorio, los dashboards y las recomendaciones de negocio.

## Pregunta de negocio

> ¿Qué patrones de ventas, clientes, categorías y logística pueden ayudar a una tienda online a mejorar su operación y la experiencia del cliente?

El usuario simulado es el gerente de una tienda online. El análisis busca apoyar decisiones comerciales, operativas y de retención.

## Herramientas

| Herramienta | Uso en el proyecto |
|---|---|
| MySQL | Ingesta, modelo relacional, validación y consultas analíticas |
| Python | Perfilado, análisis exploratorio y visualizaciones |
| Power BI | Tres dashboards para diferentes preguntas de negocio |
| GitHub | Documentación, control de versiones y reproducibilidad |

## Fuente de datos

Se utilizó el [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), un conjunto anonimizado de aproximadamente 100.000 pedidos de comercio electrónico brasileño entre 2016 y 2018.

La fuente contiene información de pedidos, clientes, productos, vendedores, pagos, reseñas, geolocalización y traducciones de categorías.

Los nueve archivos originales se conservan en `data/raw/` para que el proyecto pueda reproducirse. Las reglas de organización y transformación están en [data/README.md](data/README.md).

## Vista general del proyecto

```mermaid
flowchart LR
    A[Dataset Olist<br/>9 archivos CSV] --> B[data/raw<br/>archivos originales]
    B --> C[(MySQL<br/>olist_ecommerce)]
    C --> D[Validación y<br/>modelo relacional]
    D --> E[Análisis SQL]
    E --> F[Dataset analítico]
    F --> G[Análisis exploratorio<br/>en Python]
    F --> H[Dashboards<br/>en Power BI]
    G --> I[Hallazgos y recomendaciones]
    H --> I

    classDef source fill:#DBEAFE,stroke:#2563EB,color:#0F172A
    classDef database fill:#DCFCE7,stroke:#16A34A,color:#0F172A
    classDef analysis fill:#FFEDD5,stroke:#EA580C,color:#0F172A
    classDef output fill:#F3E8FF,stroke:#7C3AED,color:#0F172A
    class A,B source
    class C,D database
    class E,F analysis
    class G,H,I output
```

## Flujo ETL

```mermaid
flowchart TB
    raw[Archivos CSV originales] --> load[Carga en MySQL]
    load --> staging[Staging y controles de calidad]
    staging --> model[Modelo relacional con claves foráneas]
    model --> sql[Transformaciones y consultas SQL]
    sql --> export[Exportación del dataset analítico]
    export --> python[Análisis exploratorio en Python]
    export --> powerbi[Modelo y dashboards en Power BI]

    classDef source fill:#DBEAFE,stroke:#2563EB,color:#0F172A
    classDef database fill:#DCFCE7,stroke:#16A34A,color:#0F172A
    classDef transform fill:#FFEDD5,stroke:#EA580C,color:#0F172A
    classDef output fill:#F3E8FF,stroke:#7C3AED,color:#0F172A
    class raw source
    class load,staging,model database
    class sql,export transform
    class python,powerbi output
```

El proceso completo está documentado en [docs/etl_process.md](docs/etl_process.md).

## Modelo de datos

El modelo entidad-relación fue creado directamente en **MySQL Workbench** a partir del esquema real de `olist_ecommerce`.

![Modelo EER generado en MySQL Workbench](docs/diagrams/er_diagram_mysql.png)

El modelo físico contiene estas seis relaciones mediante `FOREIGN KEY`:

- `customers` → `orders`
- `orders` → `order_items`
- `products` → `order_items`
- `sellers` → `order_items`
- `orders` → `payments`
- `orders` → `reviews`

La geolocalización y la traducción de categorías se utilizan mediante `JOIN` analíticos, pero no se representan como claves foráneas físicas debido a la falta de unicidad o correspondencia completa de los valores.

## Análisis SQL

Las consultas SQL se encuentran en [sql/](sql/). El orden de ejecución y las preguntas de negocio están documentados en [sql/README.md](sql/README.md).

- `01_schema_mysql.sql`: creación de la base, tablas, índices y relaciones.
- `02_load_data_mysql.sql`: carga de los CSV en MySQL.
- `03_validate_mysql.sql`: conteos, estados y controles de relación.
- `04_business_analysis.sql`: métricas de ventas, categorías, entregas, clientes, pagos y vendedores.
- `05_consolidated_order_dataset.sql`: dataset analítico consolidado sin duplicar importes.

## Análisis con Python

La carpeta [python/](python/) contiene los scripts reutilizables y el notebook principal:

- `build_consolidated_dataset.py`: genera y valida `data/exports/olist_orders_consolidated.csv` replicando la lógica de `sql/05_consolidated_order_dataset.sql`.
- `profile_data.py`: perfilado inicial reproducible de los nueve CSV en `data/raw/`.
- `requirements.txt`: dependencias de Python para reproducir scripts y notebook.
- [`python/notebooks/01_exploratory_analysis.ipynb`](python/notebooks/01_exploratory_analysis.ipynb): notebook ejecutado con auditoría de calidad, validación contra SQL, análisis exploratorio, pruebas estadísticas y siete gráficos guardados en `reports/figures/`.

El notebook utiliza los nueve archivos de `data/raw/` y servirá como puente entre la validación SQL y los dashboards. El trabajo principal de calidad y modelado se realizó en MySQL. Python se utilizará para explorar el dataset consolidado, validar métricas y crear visualizaciones complementarias.

## Dashboards de Power BI

La carpeta [powerbi/](powerbi/) contiene la especificación de los dashboards y las capturas finales cuando estén construidos.

### Dashboard 1: ventas y productos

**Pregunta:** ¿Cómo evolucionan las ventas y qué categorías explican el resultado?

Incluye pedidos, ventas, flete, ticket promedio, evolución mensual, categorías y métodos de pago.

_Captura pendiente: se añadirá cuando el dashboard esté construido y validado._

### Dashboard 2: operaciones y entregas

**Pregunta:** ¿Dónde se producen los retrasos y cómo se relacionan con la satisfacción?

Incluye puntualidad, tiempo promedio de entrega, vendedores con mayor porcentaje tardío y comparación de calificaciones.

_Captura pendiente: se añadirá cuando el dashboard esté construido y validado._

### Dashboard 3: clientes y retención

**Pregunta:** ¿Qué comportamiento tienen los clientes y qué oportunidades existen para aumentar la recompra?

Incluye clientes únicos, clientes recurrentes, recompra, pedidos por cliente y métodos de pago.

_Captura pendiente: se añadirá cuando el dashboard esté construido y validado._

Consulta la especificación completa en [powerbi/README.md](powerbi/README.md).

## Estructura del repositorio

La estructura se organiza en cinco áreas principales:

```mermaid
%%{init: {"flowchart": {"nodeSpacing": 55, "rankSpacing": 65, "curve": "stepBefore"}}}%%
flowchart TB
    root[olist-ecommerce-analysis]
    bus(( ))

    root --> bus
    bus --> documentation[Documentation]
    bus --> data[Data]
    bus --> analysis[Analysis & SQL]
    bus --> visualization[Visualization]
    bus --> results[Results & Scripts]

    documentation --> documentation_content[README.md<br/>docs/]
    data --> data_content[data/raw/<br/>data/processed/<br/>data/exports]
    analysis --> analysis_content[sql/<br/>python/<br/>python/notebooks/]
    visualization --> visualization_content[powerbi/<br/>powerbi/screenshots/]
    results --> results_content[reports/<br/>hallazgos]

    documentation ~~~ data ~~~ analysis ~~~ visualization ~~~ results
    documentation_content ~~~ data_content ~~~ analysis_content ~~~ visualization_content ~~~ results_content

    classDef root fill:#172554,stroke:#1D4ED8,color:#FFFFFF,stroke-width:2px
    classDef group fill:#EDE9FE,stroke:#7C3AED,color:#0F172A,stroke-width:2px
    classDef content fill:#EFF6FF,stroke:#60A5FA,color:#0F172A,stroke-width:2px

    class root root
    class documentation,data,analysis,visualization,results group
    class documentation_content,data_content,analysis_content,visualization_content,results_content content

    style bus fill:transparent,stroke:transparent,color:transparent
```

El detalle de la organización está en [docs/project_structure.md](docs/project_structure.md).

## Validación de datos

Los conteos validados en MySQL son:

| Tabla | Filas |
|---|---:|
| `olist_orders_dataset` | 99.441 |
| `olist_customers_dataset` | 99.441 |
| `olist_order_items_dataset` | 112.650 |
| `olist_products_dataset` | 32.951 |
| `olist_sellers_dataset` | 3.095 |
| `olist_order_payments_dataset` | 103.886 |
| `olist_order_reviews_dataset` | 99.224 |
| `olist_geolocation_dataset` | 1.000.163 |
| `product_category_name_translation` | 71 |

La consulta consolidada devuelve 99.441 filas y 99.441 pedidos únicos. De ellos, 98.666 tienen artículos asociados.

## Hallazgos actuales

### Ventas y categorías

El volumen de pedidos crece durante 2017 y principios de 2018. Noviembre de 2017 fue el mes con más pedidos, con 7.451. `beleza_saude` lidera por valor de artículos, mientras `cama_mesa_banho` lidera por cantidad de pedidos. `pcs` tiene un ticket promedio alto con pocos pedidos.

[Hallazgo mensual](reports/01_monthly_sales_findings.md) · [Hallazgo por categoría](reports/02_category_findings.md)

### Operaciones y satisfacción

El 97,02% de los pedidos aparece como entregado. El 8,11% de los pedidos entregados con fechas completas llegó tarde. La calificación promedio fue 4,29 para entregas a tiempo o anticipadas y 2,57 para entregas tardías.

[Estados](reports/03_order_status_findings.md) · [Entregas](reports/04_delivery_findings.md) · [Satisfacción](reports/05_delivery_satisfaction_findings.md)

### Clientes, pagos y vendedores

La recompra observada fue de 3,12% considerando todos los estados y 3,00% considerando solo pedidos entregados. La tarjeta de crédito concentra cerca del 77% de los pedidos con pago. También existen diferencias importantes en la puntualidad de los vendedores.

[Recompra](reports/06_customer_repurchase_findings.md) · [Pagos](reports/07_payment_findings.md) · [Vendedores](reports/08_seller_findings.md) · [Puntualidad por vendedor](reports/09_seller_delivery_findings.md)

## Limitaciones

El conjunto es histórico, público y anonimizado. No contiene costos completos, comisiones ni márgenes, por lo que no se calcula utilidad. La recompra depende del tiempo disponible para que el cliente vuelva a comprar. La relación entre retrasos y calificaciones es asociativa y no prueba causalidad. Algunos pedidos carecen de artículos, pagos, reseñas o fechas completas.

## Reproducción

1. Descargar los nueve CSV del dataset de Olist y colocarlos en `data/raw/`.
2. Crear el esquema con `sql/01_schema_mysql.sql`.
3. Cargar los archivos con `sql/02_load_data_mysql.sql`.
4. Ejecutar `sql/03_validate_mysql.sql`.
5. Ejecutar `sql/04_business_analysis.sql`.
6. Crear y validar el dataset consolidado con `sql/05_consolidated_order_dataset.sql`.
7. Exportar el resultado analítico a `data/exports/`.
8. Ejecutar los scripts o notebooks de `python/`.
9. Construir los dashboards y guardar sus capturas en `powerbi/screenshots/`.

## Estado del proyecto

- Esquema y carga de datos en MySQL: completado.
- Seis relaciones físicas mediante `FOREIGN KEY`: completado.
- Validación de datos y análisis SQL: completado.
- Documentación ETL, arquitectura y estructura: completado.
- Análisis exploratorio en Python: completado (`python/build_consolidated_dataset.py`, `python/profile_data.py`, `python/notebooks/01_exploratory_analysis.ipynb` ejecutado y gráficos en `reports/figures/`).
- Dashboards de Power BI: modelo semántico `.pbip` corregido y completado (`DimFecha`, 20 medidas DAX, tema y scripts M en `powerbi/`); pendiente armar el lienzo visual de las 3 páginas y guardar capturas en `powerbi/screenshots/`.
- Documentación final (`docs/data_dictionary.md`, `reports/final_report.md` y limpieza de encabezados en `reports/`): completado.
- Modelo EER de MySQL Workbench (`.mwb` y `.png`): completado en `docs/diagrams/`.
