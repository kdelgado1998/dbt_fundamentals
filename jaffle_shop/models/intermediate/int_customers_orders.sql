-- This is an intermediate model that combines customer and order data from the staging models.

with customers as (

    select
        id as customer_id,
        name
    from {{ ref('stg_customers') }}

),

orders as (

    select
        order_id,
        customer_id,
        order_date,
        status
    from {{ ref('stg_orders') }}

)

select
    customers.customer_id,
    customers.name,
    orders.order_id,
    orders.order_date,
    orders.status

from customers


left join orders
    on customers.customer_id = orders.customer_id