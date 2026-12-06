{{
    config(
        materialized='incremental',
        unique_key=['order_id', 'order_item_id'],
        on_schema_change='fail'
    )
}}

with items as (
    select * from {{ ref('int_order_items_enriched') }}
),

orders as (
    select
        order_id,
        customer_unique_id,
        purchase_date,
        purchased_at,
        order_status
    from {{ ref('int_orders_enriched') }}
)

{% if is_incremental() %},
max_watermark as (
    select coalesce(max(purchased_at), timestamp '1900-01-01') as max_purchased_at
    from {{ this }}
)
{% endif %}

select
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,
    o.customer_unique_id,
    o.purchase_date,
    o.purchased_at,
    o.order_status,
    i.shipping_limit_at,
    i.item_price,
    i.freight_value,
    i.total_item_value,
    i.category_name_en
from items i
inner join orders o
    on i.order_id = o.order_id
{% if is_incremental() %}
cross join max_watermark mw
where o.purchased_at >= mw.max_purchased_at
{% endif %}