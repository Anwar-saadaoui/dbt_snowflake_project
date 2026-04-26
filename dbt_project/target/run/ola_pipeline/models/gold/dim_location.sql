
  
    

        create or replace transient table OLA_DB.BRONZE_GOLD.dim_location
         as
        (

-- Union pickup + drop to get all unique locations
SELECT DISTINCT
    location_name,
    'Pickup'                                               AS location_role
FROM (
    SELECT DISTINCT pickup_location AS location_name
    FROM OLA_DB.BRONZE_SILVER.silver_bookings
    WHERE pickup_location IS NOT NULL
)

UNION

SELECT DISTINCT
    location_name,
    'Drop'
FROM (
    SELECT DISTINCT drop_location AS location_name
    FROM OLA_DB.BRONZE_SILVER.silver_bookings
    WHERE drop_location IS NOT NULL
)
        );
      
  