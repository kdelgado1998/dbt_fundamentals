-- This model checks the first and last order dates for customers in the jaffle_shop database.

select
    min(order_date) as first_order_date,
    max(order_date) as last_order_date,
    count(order_id) as total_orders
from {{ ref('int_customers_orders') }}