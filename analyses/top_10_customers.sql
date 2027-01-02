-- "dbt compile" this, then run the compiled SQL in Snowflake
select customer_id, full_name, city, order_count, lifetime_value
from {{ ref('dim_customers') }}
QUALIFY row_number() over(order by lifetime_value desc) <= 10