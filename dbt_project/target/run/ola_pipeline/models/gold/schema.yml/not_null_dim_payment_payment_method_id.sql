select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select payment_method_id
from OLA_DB.BRONZE_GOLD.dim_payment
where payment_method_id is null



      
    ) dbt_internal_test