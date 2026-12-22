-- This model is used to create an intermediate table that filters orders based on their status.

{% set statuses = ['placed', 'shipped', 'completed'] %}

{% for status in statuses %}

    select "{{status}}" as order_status

    {% if not loop.last %}
        union all
    {% endif %}

{% endfor %}