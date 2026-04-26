select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select vehicle_type_id
from OLA_DB.BRONZE_GOLD.dim_vehicle
where vehicle_type_id is null



      
    ) dbt_internal_test