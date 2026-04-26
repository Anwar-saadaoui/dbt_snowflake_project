
    
    

select
    vehicle_type_id as unique_field,
    count(*) as n_records

from OLA_DB.BRONZE_GOLD.dim_vehicle
where vehicle_type_id is not null
group by vehicle_type_id
having count(*) > 1


