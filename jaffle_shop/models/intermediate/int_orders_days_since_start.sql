-- This model calculates the number of days since the start of orders for each order date.

select
    date_diff(
        order_date ,
        date '2018-01-01', 
        day
        ) as  days_since_order_start
from {{ ref('stg_orders') }}
where order_date >= date_sub(
    date '2018-04-09', 
    interval 30 day
)