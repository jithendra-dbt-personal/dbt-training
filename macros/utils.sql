{% macro clean_text(column) -%}
    trim(lower({{ column }}))
{%- endmacro %}

{% macro safe_divide(numerator, denominator) -%}
    case when {{ denominator }} = 0 then 0
         else {{ numerator }} / {{ denominator }} end
{%- endmacro %}

{% macro net_amount(quantity, price, discount_pct) -%}
    cast(round({{ quantity }} * {{ price }} * (1 - {{ discount_pct }} / 100.0), 2) as numeric(12,2))
{%- endmacro %}