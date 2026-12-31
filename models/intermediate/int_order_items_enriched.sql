with items as (
    select * from {{ ref('stg_order_items') }}
),
products as (
    select * from {{ ref('stg_products') }}
)

select
    i.order_item_id,
    i.order_id,
    i.product_id,
    i.quantity,
    i.unit_price,
    i.discount_pct,
    {{ net_amount('i.quantity', 'i.unit_price', 'i.discount_pct') }} as net_amount,
    cast(i.quantity * p.unit_cost as numeric(12,2)) as cost_amount
from items i
left join products p on i.product_id = p.product_id