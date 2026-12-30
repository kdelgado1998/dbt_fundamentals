-- Order fact table.
-- Grain: one row per order.


{{
    config(
        tags=['fact', 'daily', 'critical']
    )
}}

with orders as(
    select
        order_id,
        customer_id,
        order_date,
        status,
        1 as order_count
    from {{ref('stg_orders')}}
),


customers as(
    select 
        customer_id,
        customer_key
    from {{ref('dim_customers')}}
)

  select
    o.order_id,
    o.customer_id,
    c.customer_key,
    o.order_date,
    o.status,
    o.order_count,
    coalesce(o.status = 'completed', false) as is_completed,

    case
        when o.status = 'completed' then o.order_count
        else 0
    end as completed_order_count

from orders as o
left join customers as c
    on o.customer_id=c.customer_id