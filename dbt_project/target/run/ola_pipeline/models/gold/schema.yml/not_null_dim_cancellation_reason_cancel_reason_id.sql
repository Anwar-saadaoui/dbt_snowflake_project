select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select cancel_reason_id
from OLA_DB.BRONZE_GOLD.dim_cancellation_reason
where cancel_reason_id is null



      
    ) dbt_internal_test