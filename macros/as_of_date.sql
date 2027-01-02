{# "Today" for reports: the latest order date, so training data never goes stale.
   Override: dbt build --vars '{as_of_date: "2026-06-30"}' #}
{% macro as_of_date() -%}
    {%- if var('as_of_date', none) -%}
        cast('{{ var("as_of_date") }}' as date)
    {%- else -%}
        (select max(order_date) from {{ ref('stg_orders') }})
    {%- endif -%}
{%- endmacro %}
