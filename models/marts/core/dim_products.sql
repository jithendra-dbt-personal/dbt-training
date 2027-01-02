select
    {{ surrogate_key(['product_id']) }} as product_key,
    product_id,
    product_name,
    category,
    list_price,
    unit_cost,
    list_price - unit_cost as unit_margin
from {{ ref('stg_products') }}
