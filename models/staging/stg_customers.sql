with source as (
    select * from {{ source('retail_raw', 'raw_customers') }}
)

select
    customer_id,
    trim(first_name) as first_name,
    trim(last_name)  as last_name,
    rtrim({{ clean_text('email') }}, ',') as email,
    city,
    state,
    cast(created_at as datetime) AS created_at,
    cast(updated_at as datetime) AS updated_at
from source