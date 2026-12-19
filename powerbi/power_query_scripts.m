// =============================================================================
// Scripts de Power Query (M) — Proyecto Olist E-Commerce
// Uso: En Power BI Desktop -> Transformar datos -> Nuevo origen -> Consulta en blanco
//      -> Editor avanzado -> pega cada bloque como una consulta separada.
// Ajusta BasePath si mueves la carpeta del proyecto.
// =============================================================================


// -----------------------------------------------------------------------------
// 1. Consulta: Orders  (data/exports/olist_orders_consolidated.csv)
// -----------------------------------------------------------------------------
let
    BasePath = "C:\Users\Usuario\Documents\olist\data\exports\",
    Source = Csv.Document(
        File.Contents(BasePath & "olist_orders_consolidated.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(Headers, {
        {"order_id", type text},
        {"customer_id", type text},
        {"customer_unique_id", type text},
        {"order_status", type text},
        {"order_purchase_timestamp", type datetime},
        {"order_approved_at", type datetime},
        {"order_delivered_carrier_date", type datetime},
        {"order_delivered_customer_date", type datetime},
        {"order_estimated_delivery_date", type datetime},
        {"ventas_productos", type number},
        {"flete", type number},
        {"valor_total_pedido", type number},
        {"cantidad_items", Int64.Type},
        {"valor_pagado", type number},
        {"cantidad_registros_pago", Int64.Type},
        {"calificacion_promedio", type number},
        {"cantidad_resenas", Int64.Type},
        {"entrega_tardia", Int64.Type},
        {"dias_desde_compra_hasta_entrega", Int64.Type},
        {"customer_zip_code_prefix", type text},
        {"customer_city", type text},
        {"customer_state", type text},
        {"dias_entrega_exactos", type number},
        {"diferencia_dias_vs_estimada", Int64.Type},
        {"mes_compra", type text}
    }, "en-US"),
    AddFechaCompra = Table.AddColumn(
        Typed, "FechaCompra", each Date.From([order_purchase_timestamp]), type date
    )
in
    AddFechaCompra


// -----------------------------------------------------------------------------
// 2. Consulta: Categorias  (data/exports/olist_category_summary.csv)
// -----------------------------------------------------------------------------
let
    BasePath = "C:\Users\Usuario\Documents\olist\data\exports\",
    Source = Csv.Document(
        File.Contents(BasePath & "olist_category_summary.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(Headers, {
        {"categoria", type text},
        {"categoria_en", type text},
        {"pedidos", Int64.Type},
        {"lineas_producto", Int64.Type},
        {"ventas_productos", type number},
        {"flete", type number},
        {"ticket_promedio_pedido", type number},
        {"pct_flete_sobre_ventas", type number}
    }, "en-US")
in
    Typed


// -----------------------------------------------------------------------------
// 3. Consulta: Pagos  (data/exports/olist_payment_summary.csv)
// -----------------------------------------------------------------------------
let
    BasePath = "C:\Users\Usuario\Documents\olist\data\exports\",
    Source = Csv.Document(
        File.Contents(BasePath & "olist_payment_summary.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(Headers, {
        {"payment_type", type text},
        {"registros_pago", Int64.Type},
        {"pedidos", Int64.Type},
        {"valor_pagado", type number},
        {"cuotas_promedio", type number},
        {"valor_promedio_registro", type number},
        {"pct_pedidos", type number},
        {"pct_valor", type number}
    }, "en-US")
in
    Typed


// -----------------------------------------------------------------------------
// 4. Consulta: Vendedores  (data/exports/olist_seller_summary.csv)
// -----------------------------------------------------------------------------
let
    BasePath = "C:\Users\Usuario\Documents\olist\data\exports\",
    Source = Csv.Document(
        File.Contents(BasePath & "olist_seller_summary.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(Headers, {
        {"seller_id", type text},
        {"seller_state", type text},
        {"pedidos", Int64.Type},
        {"lineas_producto", Int64.Type},
        {"ventas_productos", type number},
        {"flete", type number},
        {"valor_promedio_pedido", type number},
        {"pedidos_entregados", type number},
        {"entregas_tardias", type number},
        {"pct_entregas_tardias", type number}
    }, "en-US"),
    IntCols = Table.TransformColumnTypes(Typed, {
        {"pedidos_entregados", Int64.Type},
        {"entregas_tardias", Int64.Type}
    })
in
    IntCols


// -----------------------------------------------------------------------------
// 5. Consulta: ResumenMensual  (data/exports/olist_monthly_summary.csv)
// -----------------------------------------------------------------------------
let
    BasePath = "C:\Users\Usuario\Documents\olist\data\exports\",
    Source = Csv.Document(
        File.Contents(BasePath & "olist_monthly_summary.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed = Table.TransformColumnTypes(Headers, {
        {"mes_compra", type text},
        {"pedidos", Int64.Type},
        {"ventas_productos", type number},
        {"flete", type number},
        {"valor_total", type number},
        {"ticket_promedio", type number}
    }, "en-US")
in
    Typed
