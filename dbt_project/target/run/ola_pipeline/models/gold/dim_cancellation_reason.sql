
  
    

        create or replace transient table OLA_DB.BRONZE_GOLD.dim_cancellation_reason
         as
        (

WITH customer_reasons AS (
    SELECT DISTINCT
        customer_cancel_reason                             AS reason,
        'Customer'                                         AS cancelled_by
    FROM OLA_DB.BRONZE_SILVER.silver_bookings
    WHERE customer_cancel_reason IS NOT NULL
),

driver_reasons AS (
    SELECT DISTINCT
        driver_cancel_reason                               AS reason,
        'Driver'                                           AS cancelled_by
    FROM OLA_DB.BRONZE_SILVER.silver_bookings
    WHERE driver_cancel_reason IS NOT NULL
)

SELECT
    md5(cast(coalesce(cast(reason as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(cancelled_by as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) AS cancel_reason_id,
    reason,
    cancelled_by
FROM (
    SELECT * FROM customer_reasons
    UNION ALL
    SELECT * FROM driver_reasons
)
        );
      
  