-- stg_taxi_trips.sql
-- Cleans and standardizes raw NYC yellow taxi trip data.
-- Filters out invalid records (nulls, zero fares, impossible durations).

with source as (
    select * from raw.yellow_taxi_trips
),

cleaned as (
    select
        -- identifiers
        VendorID                            as vendor_id,

        -- timestamps
        tpep_pickup_datetime                as pickup_at,
        tpep_dropoff_datetime               as dropoff_at,

        -- derived time fields
        date_trunc('hour', tpep_pickup_datetime)    as pickup_hour,
        dayofweek(tpep_pickup_datetime)             as pickup_day_of_week,
        hour(tpep_pickup_datetime)                  as pickup_hour_of_day,

        -- trip details
        passenger_count,
        trip_distance,
        RatecodeID                          as rate_code_id,
        store_and_fwd_flag,
        PULocationID                        as pickup_location_id,
        DOLocationID                        as dropoff_location_id,

        -- payment
        payment_type,
        fare_amount,
        extra,
        mta_tax,
        tip_amount,
        tolls_amount,
        improvement_surcharge,
        total_amount,
        congestion_surcharge,
        airport_fee,

        -- derived
        datediff('minute', tpep_pickup_datetime, tpep_dropoff_datetime) as trip_duration_minutes,
        tip_amount / nullif(fare_amount, 0)                              as tip_pct

    from source
    where
        tpep_pickup_datetime is not null
        and tpep_dropoff_datetime is not null
        and fare_amount > 0
        and trip_distance > 0
        and passenger_count > 0
        and tpep_dropoff_datetime > tpep_pickup_datetime
)

select * from cleaned
