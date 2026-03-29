-- stg_taxi_trips.sql
-- Cleans and standardizes raw NYC yellow taxi trip data.
-- Filters out invalid records (nulls, zero fares, impossible durations).

with source as (
    select
        *,
        try_to_timestamp(tpep_pickup_datetime) as pickup_ts,
        try_to_timestamp(tpep_dropoff_datetime) as dropoff_ts
    from raw.yellow_taxi_trips
),

cleaned as (
    select
        vendorid                                        as vendor_id,

        pickup_ts                                       as pickup_at,
        dropoff_ts                                      as dropoff_at,

        date_trunc('hour', pickup_ts)                   as pickup_hour,
        dayofweek(pickup_ts)                            as pickup_day_of_week,
        hour(pickup_ts)                                 as pickup_hour_of_day,

        passenger_count::integer                        as passenger_count,
        trip_distance::float                            as trip_distance,
        ratecodeid::integer                             as rate_code_id,
        store_and_fwd_flag,
        pulocationid::integer                           as pickup_location_id,
        dolocationid::integer                           as dropoff_location_id,

        payment_type::integer                           as payment_type,
        fare_amount::float                              as fare_amount,
        extra::float                                    as extra,
        mta_tax::float                                  as mta_tax,
        tip_amount::float                               as tip_amount,
        tolls_amount::float                             as tolls_amount,
        improvement_surcharge::float                    as improvement_surcharge,
        total_amount::float                             as total_amount,
        congestion_surcharge::float                     as congestion_surcharge,
        airport_fee::float                              as airport_fee,

        datediff('minute', pickup_ts, dropoff_ts)       as trip_duration_minutes,
        tip_amount::float / nullif(fare_amount::float, 0) as tip_pct

    from source
    where
        pickup_ts is not null
        and dropoff_ts is not null
        and fare_amount::float > 0
        and trip_distance::float > 0
        and passenger_count::integer > 0
        and dropoff_ts > pickup_ts
)

select * from cleaned
