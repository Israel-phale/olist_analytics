select
    trim(review_id) as review_id,
    trim(order_id) as order_id,
    cast(review_score as integer) as review_score,
    trim(review_comment_title) as review_comment_title,
    trim(review_comment_message) as review_comment_message,
    cast(review_creation_date as timestamp) as review_created_at,
    cast(review_answer_timestamp as timestamp) as review_answered_at
from {{ source('raw', 'order_reviews') }}