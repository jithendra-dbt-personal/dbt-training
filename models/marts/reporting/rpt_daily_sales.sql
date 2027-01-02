with daily as (
    select
        order_date,
        sum(order_count) as order_count,
        sum(revenue)     as revenue,
        sum(profit)      as profit
    from {{ ref('fct_daily_sales') }}
    where order_date <= {{ as_of_date() }}
    group by order_date
)

select
    order_date,
    order_count,
    revenue,
    profit,
    sum(revenue) over (order by order_date rows between 6 preceding and current row) as revenue_last_7_days,
    sum(revenue) over (
        partition by extract(year from order_date), extract(month from order_date)
        order by order_date rows between unbounded preceding and current row
    ) as revenue_month_to_date
from daily
