select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select booking_value
from OLA_DB.BRONZE_SILVER.silver_bookings
where booking_value is null



      
    ) dbt_internal_test