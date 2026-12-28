-- Validates that both fact tables have the same row count.

with original as (

    select
        count(*) as total_orders
    from {{ ref('fct_orders') }}

),

partitioned as (

    select
        count(*) as total_orders
    from {{ ref('fct_orders_partitioned') }}

)

select
    o.total_orders as original_count,
    p.total_orders as partitioned_count
from original as o
cross join partitioned as p
where o.total_orders != p.total_orders