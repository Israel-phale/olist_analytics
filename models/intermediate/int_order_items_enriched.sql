with order_items as (
    select * from {{ ref('stg_order_items') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

translations as (
    select * from {{ ref('stg_product_category_translation') }}
)

select
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    oi.shipping_limit_at,
    oi.item_price,
    oi.freight_value,
    (oi.item_price + oi.freight_value) as total_item_value,
    coalesce(t.category_name_en, p.category_name_pt, 'uncategorized') as category_name_en,
    p.weight_g,
    p.length_cm,
    p.height_cm,
    p.width_cm
from order_items oi
left join products p
    on oi.product_id = p.product_id
left join translations t
    on p.category_name_pt = t.category_name_pt