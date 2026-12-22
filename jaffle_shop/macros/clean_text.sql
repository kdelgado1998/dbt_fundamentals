-- Macro that clean up text parameter

{% macro clean_text (column_name) %}

    lower({{column_name}})

{% endmacro %}