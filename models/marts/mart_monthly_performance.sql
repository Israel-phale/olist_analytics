select
    d.year_month,
    d.year_number,
    d.month_number,
    d.month_name,
    count(distinct f.order_id) as total_orders,
    count(distinct f.customer_unique_id) as unique_customers,
    sum(f.total_items) as total_items_sold,
    round(sum(f.total_payment_value), 2) as total_revenue,
    round(avg(f.total_payment_value), 2) as avg_order_value,
    round(avg(f.delivery_days), 1) as avg_delivery_days,
    round(avg(f.avg_review_score), 2) as avg_review_score
from {{ ref('fct_orders') }} f
left join {{ ref('dim_dates') }} d
    on f.purchase_date = d.date_day
where f.order_status not in ('canceled', 'unavailable')
group by
    d.year_month,
    d.year_number,
    d.month_number,
    d.month_name
order by d.year_month