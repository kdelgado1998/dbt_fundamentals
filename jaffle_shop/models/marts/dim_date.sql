-- Calendar dimension.
-- Grain: one row per calendar day.

{{
    config(
        tags=['dimension', 'calendar']
    )
}}


with dates as (

    select 
        calendar_date
    from 
        unnest(
            generate_date_array(
                DATE '2018-01-01',
                DATE '2018-12-31',
                interval 1 day
            )
    ) as calendar_date

)



select
    calendar_date,
    extract(year from calendar_date) as year,
    extract(quarter from calendar_date) as quarter,
    extract(month from calendar_date) as month,
    extract(day from calendar_date) as day,
    extract(dayofweek from calendar_date) as day_of_week,
    format_date('%B', calendar_date) as month_name,
    format_date('%A', calendar_date) as day_name,
    extract(dayofweek from calendar_date) in (1, 7) as is_weekend
from dates