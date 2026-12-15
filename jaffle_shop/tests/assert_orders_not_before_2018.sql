

select 
    order_id
from {{ ref('stg_orders') }}
where order_date < DATE '2018-01-01'