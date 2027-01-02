{# adapter.dispatch: one macro, different SQL per warehouse #}
{% macro day_name(column) -%}
    {{ return(adapter.dispatch('day_name', 'retail_dbt')(column)) }}
{%- endmacro %}

{% macro default__day_name(column) -%}
    dayname({{ column }})
{%- endmacro %}
