with suppliers as (
    select * from {{ ref('stg_tpch_suppliers') }}
),

nations as (
    select * from {{ ref('stg_tpch_nations') }}
),

regions as (
    select * from {{ ref('stg_tpch_regions') }}
),

supplier_metrics as (
    select
        supplier_key,
        count(distinct order_key)                       as total_orders_supplied,
        sum(quantity)                                   as total_quantity_supplied,
        sum(net_price)                                  as total_revenue_generated,
        avg(discount_percentage)                        as avg_discount_pct
    from {{ ref('tpch_order_items') }}
    group by supplier_key
),

final as (
    select
        suppliers.supplier_key,
        suppliers.supplier_name,
        suppliers.account_balance,
        suppliers.phone,
        nations.nation_name,
        regions.region_name,
        supplier_metrics.total_orders_supplied,
        supplier_metrics.total_quantity_supplied,
        supplier_metrics.total_revenue_generated,
        round(supplier_metrics.avg_discount_pct, 4)    as avg_discount_pct

    from suppliers
    inner join nations          using (nation_key)
    inner join regions          using (region_key)
    left join supplier_metrics  using (supplier_key)
)

select * from final
