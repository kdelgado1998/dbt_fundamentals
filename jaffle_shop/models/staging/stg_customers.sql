-- Model for Customers table

select
    id,
    concat(first_name, ' ', last_name) as name,
from {{ source('jaffle_shop', 'customers') }}


