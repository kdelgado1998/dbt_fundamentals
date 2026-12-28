-- Customer dimension with a surrogate key.
-- Grain: one row per customer.

{{
    config(
        tags=['dimension', 'daily']
    )
}}

select  
    {{ generate_surrogate_key('id') }} as customer_key,
    id as customer_id,
    name as customer_name
from {{ ref('stg_customers') }}
order by customer_id