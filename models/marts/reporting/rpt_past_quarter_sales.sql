-- previous full calendar quarter
with period as (
    select
        cast({{ dbt.dateadd('quarter', -1, dbt.date_trunc('quarter', as_of_date())) }} as date) as start_date,
        cast({{ dbt.date_trunc('quarter', as_of_date()) }} as date) as end_date
)

select
    p.start_date as period_start,
    s.store_name,
    sum(f.order_count) as order_count,
    sum(f.units_sold)  as units_sold,
    sum(f.revenue)     as revenue,
    sum(f.profit)      as profit
from {{ ref('fct_daily_sales') }} f
join period p on f.order_date >= p.start_date and f.order_date < p.end_date
join {{ ref('dim_stores') }} s on f.store_key = s.store_key
group by p.start_date, s.store_name
