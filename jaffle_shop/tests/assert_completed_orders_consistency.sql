-- Validates the consistency of the completed orders measure.

select 
    order_id,
    completed_order_count,
    status
from {{ ref('fct_orders') }}
where 
    (status IN ('completed') and completed_order_count != 1)
    OR
    (status != 'completed' and completed_order_count != 0)