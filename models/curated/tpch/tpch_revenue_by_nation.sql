with orders as (
    select * from {{ ref('tpch_orders') }}
),

customers as (
    select * from {{ ref('stg_tpch_customers') }}
),

nations as (
    select * from {{ ref('stg_tpch_nations') }}
),

regions as (
    select * from {{ ref('stg_tpch_regions') }}
),

final as (
    select
        regions.region_name,
        nations.nation_name,
        date_trunc('year', orders.order_date)           as order_year,
        count(distinct orders.order_key)                as total_orders,
        count(distinct orders.customer_key)             as total_customers,
        sum(orders.gross_item_sales_amount)             as gross_revenue,
        sum(orders.discounted_item_sales_amount)        as discounted_revenue,
        sum(orders.net_item_sales_amount)               as net_revenue,
        round(
            avg(orders.net_item_sales_amount), 2
        )                                               as avg_order_value

    from orders
    inner join customers    using (customer_key)
    inner join nations      on customers.nation_key = nations.nation_key
    inner join regions      using (region_key)

    group by 1, 2, 3
)

select * from final
