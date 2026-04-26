
    
    

select
    cancel_reason_id as unique_field,
    count(*) as n_records

from OLA_DB.BRONZE_GOLD.dim_cancellation_reason
where cancel_reason_id is not null
group by cancel_reason_id
having count(*) > 1


