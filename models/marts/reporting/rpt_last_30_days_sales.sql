select
    order_date,
    sum(order_count) as order_count,
    sum(revenue)     as revenue,
    sum(profit)      as profit
from {{ ref('fct_daily_sales') }}
where order_date > cast({{ dbt.dateadd('day', -30, as_of_date()) }} as date)
  and order_date <= {{ as_of_date() }}
group by order_date