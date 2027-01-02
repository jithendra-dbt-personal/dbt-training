select
    p.category,
    p.product_name,
    sum(f.quantity)      as units_sold,
    sum(f.net_amount)    as revenue,
    sum(f.profit_amount) as profit,
    rank() over (partition by p.category order by sum(f.net_amount) desc) as rank_in_category
from {{ ref('fct_order_items') }} f
join {{ ref('dim_products') }} p on f.product_key = p.product_key
where f.order_status not in ('cancelled', 'returned')
group by p.category, p.product_name
