select payment_id, order_id, payment_method, payment_amount 
from {{ ref('fct_payments') }}
QUALIFY row_number() over(order by payment_amount desc) <= 10