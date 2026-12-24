-- This model calculates the total number of orders by month.

select 
    date_trunc(order_date, month) as month_start,
    count(order_id) as total_orders
from {{ ref('stg_orders') }}
group by month_start
order by month_start

