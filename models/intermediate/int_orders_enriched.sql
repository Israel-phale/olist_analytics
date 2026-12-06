with orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
),

payments as (
    select * from {{ ref('int_order_payments_pivoted') }}
),

items_agg as (
    select
        order_id,
        count(*) as total_items,
        sum(item_price) as total_items_price,
        sum(freight_value) as total_freight_value,
        sum(total_item_value) as gross_order_value
    from {{ ref('int_order_items_enriched') }}
    group by order_id
),

reviews_agg as (
    select
        order_id,
        avg(review_score) as avg_review_score,
        count(*) as review_count
    from {{ ref('stg_order_reviews') }}
    group by order_id
)

select
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.city as customer_city,
    c.state as customer_state,
    o.order_status,
    o.purchased_at,
    cast(o.purchased_at as date) as purchase_date,
    o.approved_at,
    o.delivered_carrier_at,
    o.delivered_customer_at,
    o.estimated_delivery_at,
    date_diff('day', o.purchased_at, o.delivered_customer_at) as delivery_days,
    date_diff('day', o.estimated_delivery_at, o.delivered_customer_at) as delivery_vs_estimated_days,
    coalesce(i.total_items, 0) as total_items,
    coalesce(i.total_items_price, 0) as total_items_price,
    coalesce(i.total_freight_value, 0) as total_freight_value,
    coalesce(i.gross_order_value, 0) as gross_order_value,
    coalesce(p.total_payment_value, 0) as total_payment_value,
    p.primary_payment_type,
    coalesce(p.max_installments, 0) as max_installments,
    r.avg_review_score
from orders o
left join customers c
    on o.customer_id = c.customer_id
left join payments p
    on o.order_id = p.order_id
left join items_agg i
    on o.order_id = i.order_id
left join reviews_agg r
    on o.order_id = r.order_id