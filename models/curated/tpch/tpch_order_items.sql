with line_items as (
    select * from {{ ref('stg_tpch_line_items') }}
),

parts as (
    select * from {{ ref('stg_tpch_parts') }}
),

suppliers as (
    select * from {{ ref('stg_tpch_suppliers') }}
),

final as (
    select
        line_items.order_key,
        line_items.line_number,
        line_items.part_key,
        parts.part_name,
        parts.part_type,
        parts.brand,
        line_items.supplier_key,
        suppliers.supplier_name,
        line_items.quantity,
        line_items.extended_price,
        line_items.discount_percentage,
        line_items.tax_rate,
        round(
            line_items.extended_price * (1 - line_items.discount_percentage), 2
        )                                               as discounted_price,
        round(
            line_items.extended_price * (1 - line_items.discount_percentage) * (1 + line_items.tax_rate), 2
        )                                               as net_price,
        line_items.return_flag,
        line_items.status_code,
        line_items.ship_date,
        line_items.commit_date,
        line_items.receipt_date,
        line_items.ship_mode

    from line_items
    inner join parts     using (part_key)
    inner join suppliers using (supplier_key)
)

select * from final
