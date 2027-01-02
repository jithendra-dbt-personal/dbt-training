with customers as (
    select * from {{ ref('stg_customers') }}
),
orders as (
    select
        o.customer_id,
        min(o.order_date)   as first_order_date,
        max(o.order_date)   as last_order_date,
        count(*)            as order_count,
        sum(t.order_amount) as lifetime_value,
        count_if(lower(o.order_status) in ('cancelled', 'returned')) as cancelled_returned_count
    from {{ ref('stg_orders') }} o
    join {{ ref('int_order_totals') }} t on o.order_id = t.order_id
    where o.order_status not in ('cancelled', 'returned')
    group by o.customer_id
)

select
    {{ surrogate_key(['c.customer_id']) }} as customer_key,
    c.customer_id,
    c.first_name || ' ' || c.last_name as full_name,
    c.email,
    c.city,
    c.state,
    c.created_at,
    o.first_order_date,
    o.last_order_date,
    coalesce(o.order_count, 0)    as order_count,
    coalesce(o.lifetime_value, 0) as lifetime_value,
    coalesce(o.cancelled_returned_count, 0) as cancelled_returned_count,
    case
        when o.order_count is null then 'prospect'
        when o.order_count = 1 then 'new'
        else 'repeat'
    end as customer_segment
from customers c
left join orders o on c.customer_id = o.customer_id