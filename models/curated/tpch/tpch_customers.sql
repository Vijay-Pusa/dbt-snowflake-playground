with customers as (
    select * from {{ ref('stg_tpch_customers') }}
),

nations as (
    select * from {{ ref('stg_tpch_nations') }}
),

regions as (
    select * from {{ ref('stg_tpch_regions') }}
),

orders as (
    select
        customer_key,
        count(order_key)                                as total_orders,
        min(order_date)                                 as first_order_date,
        max(order_date)                                 as most_recent_order_date,
        sum(net_item_sales_amount)                      as lifetime_value
    from {{ ref('tpch_orders') }}
    group by customer_key
),

final as (
    select
        customers.customer_key,
        customers.customer_name,
        customers.market_segment,
        customers.account_balance,
        customers.phone,
        nations.nation_name,
        regions.region_name,
        orders.total_orders,
        orders.first_order_date,
        orders.most_recent_order_date,
        orders.lifetime_value

    from customers
    inner join nations  using (nation_key)
    inner join regions  using (region_key)
    left join orders    using (customer_key)
)

select * from final
