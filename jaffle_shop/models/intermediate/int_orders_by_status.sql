-- This model is used to create an intermediate table that filters orders based on their status.

{% set selected_status = 'shipped' %}

{% if selected_status == 'completed' %}
    select 
        order_id,
        customer_id,
        status
    from {{ ref('stg_orders') }}
    where status = '{{ selected_status }}'

{% elif selected_status == 'shipped' %}
    select
        order_id,
        customer_id,
        status
    from {{ ref('stg_orders') }}
    where status = '{{ selected_status }}'

{% endif %}
