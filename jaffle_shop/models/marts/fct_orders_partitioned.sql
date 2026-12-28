-- Partitioned and clustered order fact table.
-- Simulated partition dates for BigQuery Sandbox.
-- Grain: one row per order.

{{
    config(
        materialized='table',
        partition_by={
            'field': 'partition_date',
            'data_type': 'date',
            'granularity': 'day'
        },
        cluster_by=['customer_id', 'status']
    )
}}

select
    order_id,
    customer_id,
    customer_key,
    order_date,
    status,
    order_count,

    date_add(
        date_sub(current_date(), interval 12 day),
        interval extract(month from order_date) day
    ) as partition_date

from {{ ref('fct_orders') }}