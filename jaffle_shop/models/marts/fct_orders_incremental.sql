-- Model for Orders table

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
    select max(order_date)
    from {{ this }}
)

{% endif %}
