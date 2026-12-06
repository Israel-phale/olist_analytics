with orders_enriched as (
    select * from {{ ref('int_orders_enriched') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
),

customer_orders as (
    select
        customer_unique_id,
        min(purchased_at) as first_order_at,
        max(purchased_at) as most_recent_order_at,
        count(distinct order_id) as lifetime_orders,
        sum(total_payment_value) as lifetime_spend
    from orders_enriched
    group by customer_unique_id
),

customer_location as (
    select
        customer_unique_id,
        any_value(zip_code_prefix) as zip_code_prefix,
        any_value(city) as city,
        any_value(state) as state
    from customers
    group by customer_unique_id
)

select
    loc.customer_unique_id,
    loc.zip_code_prefix,
    loc.city,
    loc.state,
    co.first_order_at,
    co.most_recent_order_at,
    coalesce(co.lifetime_orders, 0) as lifetime_orders,
    coalesce(co.lifetime_spend, 0) as lifetime_spend
from customer_location loc
left join customer_orders co
    on loc.customer_unique_id = co.customer_unique_id