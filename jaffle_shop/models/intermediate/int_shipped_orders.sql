-- Intermediate model for shipped orders

{%- set order_status = 'shipped' -%}

select 
    order_id,
    customer_id,
    status
from {{ ref('stg_orders') }}
where status = '{{order_status}}'