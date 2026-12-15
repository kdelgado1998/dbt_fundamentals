-- This model view a table of orders with the previous order date for each customer.

select 
    order_id,
    customer_id,
    order_date,
    lag(order_date) over (
        partition by customer_id 
        order by order_date) 
        as previous_order_date   
from {{ ref('stg_orders') }}
