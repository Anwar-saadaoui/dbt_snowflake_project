
    
    

select
    fact_id as unique_field,
    count(*) as n_records

from OLA_DB.BRONZE_GOLD.fact_bookings
where fact_id is not null
group by fact_id
having count(*) > 1


