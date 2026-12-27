


with customers as (
    select 
        customer_key,
        customer_name
    from {{ ref('dim_customers') }}
),

dates as (
    select
        calendar_date,
        year,
        quarter
    from {{ ref('dim_date') }}
),

orders as (
    select
        customer_key,
        order_date,
        status,
        order_count
    from {{ ref('fct_orders') }}
)

select
    c.customer_key,
    c.customer_name,
    d.year,
    d.quarter,
    sum(o.order_count) as completed_orders
from customers as c
inner join orders as o
    on c.customer_key=o.customer_key
inner join dates as d
    on d.calendar_date=o.order_date
where o.status = 'completed'
group by
    c.customer_key,
    c.customer_name,
    d.year,
    d.quarter
order by
    c.customer_key,
    c.customer_name,
    d.year,
    d.quarter

