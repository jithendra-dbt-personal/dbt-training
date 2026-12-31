with source as (
    select * from {{ source('retail_raw', 'raw_stores') }}
)

select
    store_id,
    store_name,
    city,
    state,
    cast(opened_date as datetime) as opened_date
from source
