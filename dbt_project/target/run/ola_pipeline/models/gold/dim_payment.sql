
  
    

        create or replace transient table OLA_DB.BRONZE_GOLD.dim_payment
         as
        (

SELECT DISTINCT
    payment_method                                         AS payment_method_id,
    INITCAP(payment_method)                                AS payment_method_name,

    CASE
        WHEN UPPER(payment_method) IN ('CASH')             THEN 'Offline'
        WHEN UPPER(payment_method) IN ('UPI', 'CARD',
             'CREDIT CARD', 'DEBIT CARD', 'WALLET')        THEN 'Digital'
        ELSE 'Other'
    END                                                    AS payment_category

FROM OLA_DB.BRONZE_SILVER.silver_bookings
WHERE payment_method IS NOT NULL
        );
      
  