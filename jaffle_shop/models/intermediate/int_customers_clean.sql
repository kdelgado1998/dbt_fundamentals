-- Int model that cleans up name

select 
    id,
    name,
    {{ clean_text_advanced('name') }} as cleaned_name
from {{ref('stg_customers')}}