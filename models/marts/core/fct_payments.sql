select
    p.payment_id,
    p.order_id,
    {{ surrogate_key(['o.customer_id']) }} as customer_key,
    cast(p.paid_at as date) as payment_date,
    p.payment_method,
    p.payment_status,
    p.payment_amount
from {{ ref('stg_payments') }} p
join {{ ref('stg_orders') }} o on p.order_id = o.order_id
