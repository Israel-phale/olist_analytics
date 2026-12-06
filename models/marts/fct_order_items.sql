with items as (
    select * from {{ ref('int_order_items_enriched') }}
),

orders as (
    select
        order_id,
        customer_unique_id,
        purchase_date,
        order_status
    from {{ ref('int_orders_enriched') }}
)

select
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,
    o.customer_unique_id,
    o.purchase_date,
    o.order_status,
    i.shipping_limit_at,
    i.item_price,
    i.freight_value,
    i.total_item_value,
    i.category_name_en
from items i
left join orders o
    on i.order_id = o.order_id