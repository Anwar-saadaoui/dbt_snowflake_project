
  
    

        create or replace transient table OLA_DB.BRONZE_SILVER.silver_bookings
         as
        (

WITH raw AS (
    SELECT * FROM OLA_DB.BRONZE_BRONZE.bronze_bookings
),

cleaned AS (
    SELECT
        -- IDs
        TRIM(BOOKING_ID)                                    AS booking_id,
        TRIM(CUSTOMER_ID)                                   AS customer_id,

        -- Date/time
        TRY_TO_DATE(DATE, 'DD-MM-YYYY')                    AS booking_date,
        TRY_TO_TIME(TIME, 'HH24:MI:SS')                    AS booking_time,

        -- Categorical
        TRIM(BOOKING_STATUS)                                AS booking_status,
        TRIM(INITCAP(VEHICLE_TYPE))                         AS vehicle_type,
        TRIM(INITCAP(PICKUP_LOCATION))                      AS pickup_location,
        TRIM(INITCAP(DROP_LOCATION))                        AS drop_location,
        TRIM(INITCAP(PAYMENT_METHOD))                       AS payment_method,

        -- Numeric — safe casting
        TRY_TO_DECIMAL(AVG_VTAT, 10, 2)                    AS avg_vtat_min,
        TRY_TO_DECIMAL(AVG_CTAT, 10, 2)                    AS avg_ctat_min,
        COALESCE(TRY_TO_DECIMAL(BOOKING_VALUE, 10, 2), 0)  AS booking_value,
        TRY_TO_DECIMAL(RIDE_DISTANCE, 10, 2)               AS ride_distance_km,
        TRY_TO_DECIMAL(DRIVER_RATINGS, 3, 1)               AS driver_rating,
        TRY_TO_DECIMAL(CUSTOMER_RATING, 3, 1)              AS customer_rating,

        -- Cancellation flags
        CASE WHEN UPPER(CANCELLED_RIDES_BY_CUSTOMER) = '1'
             THEN TRUE ELSE FALSE END                        AS is_cancelled_by_customer,
        NULLIF(TRIM(REASON_FOR_CANCELLING_BY_CUSTOMER), '')  AS customer_cancel_reason,

        CASE WHEN UPPER(CANCELLED_RIDES_BY_DRIVER) = '1'
             THEN TRUE ELSE FALSE END                        AS is_cancelled_by_driver,
        NULLIF(TRIM(DRIVER_CANCELLATION_REASON), '')         AS driver_cancel_reason,

        -- Incomplete ride flag
        CASE WHEN UPPER(INCOMPLETE_RIDES) = '1'
             THEN TRUE ELSE FALSE END                        AS is_incomplete,
        NULLIF(TRIM(INCOMPLETE_RIDES_REASON), '')            AS incomplete_reason,

        -- Metadata
        _LOADED_AT                                           AS loaded_at

    FROM raw
    WHERE BOOKING_ID IS NOT NULL
      AND TRIM(BOOKING_ID) != ''
),

deduped AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY booking_id
            ORDER BY loaded_at DESC
        ) AS rn
    FROM cleaned
)

SELECT * EXCLUDE(rn) FROM deduped WHERE rn = 1
        );
      
  