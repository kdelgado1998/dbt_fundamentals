-- Temporary model to validate CI failure detection.

select
    order_id
from {{ ref('stg_orders_nonexistent') }}