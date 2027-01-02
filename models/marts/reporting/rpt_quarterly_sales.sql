with quarterly as (
    select
        d.year_number,
        d.quarter_number,
        sum(f.order_count) as order_count,
        sum(f.revenue)     as revenue,
        sum(f.profit)      as profit
    from {{ ref('fct_daily_sales') }} f
    join {{ ref('dim_date') }} d on f.order_date = d.date_day
    group by d.year_number, d.quarter_number
)

select
    *,
    lag(revenue) over (order by year_number, quarter_number) as previous_quarter_revenue
from quarterly
