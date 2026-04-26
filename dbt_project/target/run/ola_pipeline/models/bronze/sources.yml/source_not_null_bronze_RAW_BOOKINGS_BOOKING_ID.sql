select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select BOOKING_ID
from OLA_DB.BRONZE.RAW_BOOKINGS
where BOOKING_ID is null



      
    ) dbt_internal_test