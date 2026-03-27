with orders as (
    select * from {{ ref('stg_tpch_orders') }}
),

customers as (
    select * from {{ ref('stg_tpch_customers') }}
),

order_item_summary as (
    select
        order_key,
        sum(extended_price)                             as gross_item_sales_amount,
        sum(discounted_price)                           as discounted_item_sales_amount,
        sum(net_price)                                  as net_item_sales_amount,
        count(line_number)                              as count_order_items,
        sum(quantity)                                   as total_quantity
    from {{ ref('tpch_order_items') }}
    group by order_key
),

final as (
    select
        orders.order_key,
        orders.customer_key,
        customers.customer_name,
        customers.market_segment,
        orders.status_code,
        orders.priority_code,
        orders.clerk_name,
        orders.order_date,
        orders.ship_priority,
        order_item_summary.count_order_items,
        order_item_summary.total_quantity,
        order_item_summary.gross_item_sales_amount,
        order_item_summary.discounted_item_sales_amount,
        order_item_summary.net_item_sales_amount

    from orders
    inner join customers        using (customer_key)
    inner join order_item_summary using (order_key)
)

select * from final
