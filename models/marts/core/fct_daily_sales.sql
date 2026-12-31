-- one row per day per store
select
    order_date,
    store_key,
    count(*)            as order_count,
    sum(total_quantity) as units_sold,
    sum(order_amount)   as revenue,
    sum(profit_amount)  as profit
from {{ ref('fct_orders') }}
where order_status not in ('cancelled', 'returned')
group by order_date, store_key
