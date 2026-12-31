-- "dbt compile" this, then run the compiled SQL in Snowflake
select full_name, city, order_count, lifetime_value
from {{ ref('dim_customers') }}
order by lifetime_value desc
limit 10
