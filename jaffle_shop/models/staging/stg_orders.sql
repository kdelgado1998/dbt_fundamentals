-- This is a staging model for the orders table in the jaffle_shop database.


select
    id as order_id,
    user_id as customer_id,
    order_date,
    status
from {{ source('jaffle_shop', 'orders') }}