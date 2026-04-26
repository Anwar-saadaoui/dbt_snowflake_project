
    
    

select
    payment_method_id as unique_field,
    count(*) as n_records

from OLA_DB.BRONZE_GOLD.dim_payment
where payment_method_id is not null
group by payment_method_id
having count(*) > 1


