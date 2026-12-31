{# usage: dbt run-operation show_row_counts #}
{% macro show_row_counts() %}
    {% for name in ['dim_customers', 'dim_products', 'fct_orders', 'fct_order_items'] %}
        {% set result = run_query('select count(*) from ' ~ ref(name)) %}
        {% if execute %}
            {{ log(name ~ ': ' ~ result.columns[0].values()[0], info=True) }}
        {% endif %}
    {% endfor %}
{% endmacro %}
