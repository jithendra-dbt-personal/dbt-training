-- SCD Type 2: one row per version of a customer
select
    {{ surrogate_key(['customer_id', 'dbt_valid_from']) }} as customer_version_key,
    customer_id,
    first_name,
    last_name,
    email,
    city,
    state,
    dbt_valid_from as valid_from,
    dbt_valid_to   as valid_to,
    dbt_valid_to is null as is_current,
    -- range for point-in-time joins; the first version also covers older orders
    case when row_number() over (partition by customer_id order by dbt_valid_from) = 1
         then cast('1900-01-01' as timestamp)
         else cast(dbt_valid_from as timestamp) end as effective_from,
    coalesce(cast(dbt_valid_to as timestamp), cast('9999-12-31' as timestamp)) as effective_to
from {{ ref('snap_customers') }}
