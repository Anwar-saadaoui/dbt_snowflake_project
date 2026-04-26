-- BRONZE: expose raw table as a view, zero transformation
-- Just a clean reference point on top of what Python loaded

{{ config(materialized='view', schema='BRONZE', tags=['bronze']) }}

SELECT
    DATE,
    TIME,
    BOOKING_ID,
    BOOKING_STATUS,
    CUSTOMER_ID,
    VEHICLE_TYPE,
    PICKUP_LOCATION,
    DROP_LOCATION,
    AVG_VTAT,
    AVG_CTAT,
    CANCELLED_RIDES_BY_CUSTOMER,
    REASON_FOR_CANCELLING_BY_CUSTOMER,
    CANCELLED_RIDES_BY_DRIVER,
    DRIVER_CANCELLATION_REASON,
    INCOMPLETE_RIDES,
    INCOMPLETE_RIDES_REASON,
    BOOKING_VALUE,
    RIDE_DISTANCE,
    DRIVER_RATINGS,
    CUSTOMER_RATING,
    PAYMENT_METHOD,
    _LOADED_AT
FROM {{ source('bronze', 'RAW_BOOKINGS') }}