{{ config(materialized='table', schema='GOLD', tags=['gold']) }}

WITH customer_reasons AS (
    SELECT DISTINCT
        customer_cancel_reason                             AS reason,
        'Customer'                                         AS cancelled_by
    FROM {{ ref('silver_bookings') }}
    WHERE customer_cancel_reason IS NOT NULL
),

driver_reasons AS (
    SELECT DISTINCT
        driver_cancel_reason                               AS reason,
        'Driver'                                           AS cancelled_by
    FROM {{ ref('silver_bookings') }}
    WHERE driver_cancel_reason IS NOT NULL
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['reason', 'cancelled_by']) }} AS cancel_reason_id,
    reason,
    cancelled_by
FROM (
    SELECT * FROM customer_reasons
    UNION ALL
    SELECT * FROM driver_reasons
)