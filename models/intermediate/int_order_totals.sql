with items as (
    select
        order_id,
        count(*)         as item_count,
        sum(quantity)    as total_quantity,
        sum(net_amount)  as order_amount,
        sum(cost_amount) as cost_amount
    from {{ ref('int_order_items_enriched') }}
    group by order_id
),
payments as (
    select
        order_id,
        sum(case when payment_status = 'success' then payment_amount else 0 end) as paid_amount
    from {{ ref('stg_payments') }}
    group by order_id
)

select
    items.*,
    coalesce(payments.paid_amount, 0) as paid_amount
from items
left join payments on items.order_id = payments.order_id
