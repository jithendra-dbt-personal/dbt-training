-- singular test: a paid order must be paid in full. Returned rows = failures.
select order_id, order_amount, paid_amount
from {{ ref('fct_orders') }}
where order_status != 'cancelled'
  and abs(order_amount - paid_amount) > 0.05
