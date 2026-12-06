with date_spine as (
    select
        cast(range as date) as date_day
    from range(date '2016-01-01', date '2019-01-01', interval '1 day')
)

select
    date_day,
    extract(year from date_day) as year_number,
    extract(quarter from date_day) as quarter_number,
    extract(month from date_day) as month_number,
    strftime(date_day, '%Y-%m') as year_month,
    strftime(date_day, '%B') as month_name,
    extract(day from date_day) as day_of_month,
    extract(dow from date_day) as day_of_week,
    strftime(date_day, '%A') as day_name,
    case when extract(dow from date_day) in (0, 6) then true else false end as is_weekend
from date_spine