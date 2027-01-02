select
    d.month_start,
    s.store_name,
    count(distinct f.order_id) as order_count,
    sum(f.order_amount)        as revenue,
    sum(f.profit_amount)       as profit,
    round({{ safe_divide('sum(f.profit_amount)', 'sum(f.order_amount)') }} * 100, 2) as margin_pct
from {{ ref('fct_orders') }} f
join {{ ref('dim_date') }} d on f.order_date = d.date_day
join {{ ref('dim_stores') }} s on f.store_key = s.store_key
where f.order_status not in ('cancelled', 'returned')
group by d.month_start, s.store_name
