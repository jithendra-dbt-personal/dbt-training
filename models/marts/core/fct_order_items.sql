{{ config(materialized='incremental', unique_key='order_item_id') }}

with orders as (
    select * from {{ ref('stg_orders') }}
    {% if is_incremental() %}
    where updated_at > (select max(updated_at) from {{ this }})
    {% endif %}
)

select
    i.order_item_id,
    i.order_id,
    {{ surrogate_key(['o.customer_id']) }} as customer_key,
    {{ surrogate_key(['i.product_id']) }}  as product_key,
    {{ surrogate_key(['o.store_id']) }}    as store_key,
    o.order_date,
    o.order_status,
    i.quantity,
    i.unit_price,
    i.discount_pct,
    i.net_amount,
    i.cost_amount,
    i.net_amount - i.cost_amount as profit_amount,
    c.customer_version_key,
    c.city  as city_at_order_time,
    c.state as state_at_order_time,
    o.updated_at
from {{ ref('int_order_items_enriched') }} i
join orders o
    on i.order_id = o.order_id
left join {{ ref('dim_customers_history') }} c
    on o.customer_id = c.customer_id
   and o.ordered_at >= c.effective_from
   and o.ordered_at <  c.effective_to