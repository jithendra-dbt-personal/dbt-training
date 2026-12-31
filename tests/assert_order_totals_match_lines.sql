select o.order_id
from {{ ref('fct_orders') }} o
join (
    select order_id, sum(net_amount) as line_total
    from {{ ref('fct_order_items') }}
    group by order_id
) l on o.order_id = l.order_id
where abs(o.order_amount - l.line_total) > 0.05
