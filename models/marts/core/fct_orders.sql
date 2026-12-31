{{
    config(
        materialized='incremental',
        unique_key='order_id',
        on_schema_change='append_new_columns'
    )
}}

with orders as (
    select * from {{ ref('stg_orders') }}
    {% if is_incremental() %}
    -- only new or changed orders, with a small lookback for late arrivals
    where updated_at >= (
        select {{ dbt.dateadd('day', -var('incremental_lookback_days'), 'max(updated_at)') }}
        from {{ this }}
    )
    {% endif %}
),
totals as (
    select * from {{ ref('int_order_totals') }}
)

select
    o.order_id,
    {{ surrogate_key(['o.customer_id']) }} as customer_key,
    {{ surrogate_key(['o.store_id']) }}    as store_key,
    o.order_date,
    o.order_status,
    t.item_count,
    t.total_quantity,
    t.order_amount,
    t.cost_amount,
    t.order_amount - t.cost_amount as profit_amount,
    t.paid_amount,
    o.updated_at
from orders o
left join totals t on o.order_id = t.order_id
