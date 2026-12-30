-- Validates the consistency of the is_completed flag.

select
    order_id,
    status,
    is_completed
from {{ ref('fct_orders') }}
where is_completed is distinct from
    coalesce(status = 'completed', false)