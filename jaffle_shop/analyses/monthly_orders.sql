

with dates as (

    select
        calendar_date,
        year,
        month,
        month_name
    from {{ ref('dim_date') }}
),


orders as (

    select
        order_date,
        order_id,
        order_count
    from {{ ref('fct_orders') }}
)

select 
    d.year,
    d.month,
    d.month_name,
    coalesce(sum(o.order_count), 0) as total_orders
from dates as d
left join orders as o
on  d.calendar_date=o.order_date
group by   
        d.year,
        d.month,
        d.month_name
order by
        d.year,
        d.month