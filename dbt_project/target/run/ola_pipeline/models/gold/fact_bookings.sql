
  
    

        create or replace transient table OLA_DB.BRONZE_GOLD.fact_bookings
         as
        (

SELECT
    -- Surrogate key
    md5(cast(coalesce(cast(booking_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))  AS fact_id,

    -- Foreign keys (join to dims)
    booking_id,
    customer_id,
    booking_date                                            AS date_id,
    vehicle_type                                            AS vehicle_type_id,
    pickup_location                                         AS pickup_location_id,
    drop_location                                           AS drop_location_id,
    payment_method                                          AS payment_method_id,

    -- Cancellation FK
    CASE
        WHEN is_cancelled_by_customer
        THEN md5(cast(coalesce(cast(customer_cancel_reason as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast('Customer' as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))
        WHEN is_cancelled_by_driver
        THEN md5(cast(coalesce(cast(driver_cancel_reason as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast('Driver' as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))
    END                                                     AS cancel_reason_id,

    -- Status flags
    booking_status,
    is_cancelled_by_customer,
    is_cancelled_by_driver,
    is_incomplete,

    -- Measures (the actual numbers Power BI aggregates)
    booking_value,
    ride_distance_km,
    avg_vtat_min,
    avg_ctat_min,
    driver_rating,
    customer_rating,

    -- Time
    booking_time,
    loaded_at

FROM OLA_DB.BRONZE_SILVER.silver_bookings
        );
      
  