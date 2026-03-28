-- mart_tip_analysis.sql
-- Analyzes tipping behavior across payment type, time of day, and trip distance buckets.
-- Only credit card trips (payment_type = 1) are included as cash tips are often unrecorded.

with trips as (
    select *
    from {{ ref('stg_taxi_trips') }}
    where payment_type = 1  -- credit card only; cash tips are unreliable in this dataset
),

bucketed as (
    select
        *,
        case
            when trip_distance < 1    then 'under_1_mile'
            when trip_distance < 3    then '1_to_3_miles'
            when trip_distance < 7    then '3_to_7_miles'
            when trip_distance < 15   then '7_to_15_miles'
            else 'over_15_miles'
        end as distance_bucket,

        case
            when pickup_hour_of_day between 6  and 9  then 'morning_rush'
            when pickup_hour_of_day between 10 and 15 then 'midday'
            when pickup_hour_of_day between 16 and 19 then 'evening_rush'
            when pickup_hour_of_day between 20 and 23 then 'night'
            else 'overnight'
        end as time_of_day_bucket

    from trips
),

aggregated as (
    select
        distance_bucket,
        time_of_day_bucket,

        count(*)                                        as total_trips,
        round(avg(tip_amount), 2)                       as avg_tip_amount,
        round(avg(tip_pct) * 100, 1)                   as avg_tip_pct,
        round(median(tip_pct) * 100, 1)                as median_tip_pct,
        round(avg(fare_amount), 2)                      as avg_fare_amount

    from bucketed
    group by 1, 2
)

select * from aggregated
order by distance_bucket, time_of_day_bucket
