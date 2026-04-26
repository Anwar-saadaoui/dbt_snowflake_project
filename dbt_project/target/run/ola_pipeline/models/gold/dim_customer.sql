
  
    

        create or replace transient table OLA_DB.BRONZE_GOLD.dim_customer
         as
        (

SELECT DISTINCT
    customer_id,
    COUNT(*) OVER (PARTITION BY customer_id)               AS total_bookings_ever,
    ROUND(AVG(customer_rating) OVER (
        PARTITION BY customer_id), 2)                      AS avg_rating_given,
    SUM(CASE WHEN is_cancelled_by_customer THEN 1 ELSE 0 END)
        OVER (PARTITION BY customer_id)                    AS total_cancellations,
    MIN(booking_date) OVER (PARTITION BY customer_id)      AS first_booking_date,
    MAX(booking_date) OVER (PARTITION BY customer_id)      AS last_booking_date

FROM OLA_DB.BRONZE_SILVER.silver_bookings
WHERE customer_id IS NOT NULL
        );
      
  