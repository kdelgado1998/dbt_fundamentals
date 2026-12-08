-- Model that involves the customers table and calculates the total number of customers.

select  
    id,
    name
from {{ ref('customers_sumary') }}