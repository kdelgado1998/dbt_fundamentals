--Macro that generates a surrogate key

{% macro generate_surrogate_key (column_name) %}
    to_hex(sha256(cast({{column_name}} as string)))
{% endmacro %}

