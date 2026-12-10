-- This model creates a summary of customer orders, including the total number of orders, first order date, and last order date for each customer.

select 
    customer_id,
    name,
    count(order_id) as total_orders,
    min(order_date) as first_order_date,
    max(order_date) as last_order_date
from {{ ref('int_customers_orders') }}
where order_date >= '2018-01-01'
group by customer_id, name
having count(order_id) > 1

