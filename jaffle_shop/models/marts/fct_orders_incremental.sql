-- Incremental model for orders with a 7-day lookback window.

{{
    config(
        materialized='incremental',
        unique_key='id',
        incremental_strategy='merge'
    )
}}

select
    id,
    user_id,
    order_date,
    status
from {{ source('jaffle_shop', 'orders') }}

{% if is_incremental() %}

    where order_date >= (
        select date_sub(
            coalesce(max(order_date), DATE '1900-01-01'),
            interval 7 day
        )
        from {{ this }}
    )

{% endif %}