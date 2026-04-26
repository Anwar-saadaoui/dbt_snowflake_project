
  
    

        create or replace transient table OLA_DB.BRONZE_GOLD.dim_vehicle
         as
        (

SELECT DISTINCT
    vehicle_type                                           AS vehicle_type_id,
    INITCAP(vehicle_type)                                  AS vehicle_type_name,

    -- enrich with category
    CASE
        WHEN UPPER(vehicle_type) IN ('MINI', 'MICRO')      THEN 'Economy'
        WHEN UPPER(vehicle_type) IN ('SEDAN', 'PRIME SEDAN') THEN 'Standard'
        WHEN UPPER(vehicle_type) IN ('SUV', 'PRIME SUV')   THEN 'Premium'
        WHEN UPPER(vehicle_type) = 'AUTO'                  THEN 'Budget'
        WHEN UPPER(vehicle_type) = 'BIKE'                  THEN 'Two-Wheeler'
        ELSE 'Other'
    END                                                    AS vehicle_category

FROM OLA_DB.BRONZE_SILVER.silver_bookings
WHERE vehicle_type IS NOT NULL
        );
      
  