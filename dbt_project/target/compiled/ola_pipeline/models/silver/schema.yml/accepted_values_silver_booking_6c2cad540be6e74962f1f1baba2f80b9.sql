
    
    

with all_values as (

    select
        booking_status as value_field,
        count(*) as n_records

    from OLA_DB.BRONZE_SILVER.silver_bookings
    group by booking_status

)

select *
from all_values
where value_field not in (
    'Incomplete','Cancelled by Driver','Completed','Cancelled by Customer','No Driver Found'
)


