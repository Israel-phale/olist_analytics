with payments as (
    select * from {{ ref('stg_order_payments') }}
)

select
    order_id,
    count(*) as payment_count,
    max(payment_installments) as max_installments,
    sum(payment_value) as total_payment_value,
    sum(case when payment_type = 'credit_card' then payment_value else 0 end) as credit_card_amount,
    sum(case when payment_type = 'boleto' then payment_value else 0 end) as boleto_amount,
    sum(case when payment_type = 'voucher' then payment_value else 0 end) as voucher_amount,
    sum(case when payment_type = 'debit_card' then payment_value else 0 end) as debit_card_amount,
    min(payment_type) as primary_payment_type
from payments
group by order_id