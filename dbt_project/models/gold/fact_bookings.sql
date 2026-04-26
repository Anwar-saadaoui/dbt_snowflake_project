{{ config(materialized='table', schema='GOLD', tags=['gold']) }}

SELECT
    -- Surrogate key
    {{ dbt_utils.generate_surrogate_key(['booking_id']) }}  AS fact_id,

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
        THEN {{ dbt_utils.generate_surrogate_key(['customer_cancel_reason', "'Customer'"]) }}
        WHEN is_cancelled_by_driver
        THEN {{ dbt_utils.generate_surrogate_key(['driver_cancel_reason', "'Driver'"]) }}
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

FROM {{ ref('silver_bookings') }}