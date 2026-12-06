with products as (
    select * from {{ ref('stg_products') }}
),

translations as (
    select * from {{ ref('stg_product_category_translation') }}
)

select
    p.product_id,
    coalesce(t.category_name_en, p.category_name_pt, 'uncategorized') as category_name_en,
    p.category_name_pt,
    p.product_name_length,
    p.product_description_length,
    p.product_photos_qty,
    p.weight_g,
    p.length_cm,
    p.height_cm,
    p.width_cm
from products p
left join translations t
    on p.category_name_pt = t.category_name_pt