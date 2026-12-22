-- Macro for advance text modification

{% macro clean_text_advanced (column_name, convert=true) %}

    {% if convert == true %}
        lower(trim({{column_name}}))

    {% else %}
        trim({{column_name}})
    {% endif %}

{% endmacro %}