-- mart_trips_by_hour.sql
-- Aggregates trip volume and revenue by hour of day and day of week.
-- Useful for understanding demand patterns and peak periods.

with trips as (
    select * from {{ ref('stg_taxi_trips') }}
),

aggregated as (
    select
        pickup_hour_of_day                              as hour_of_day,
        pickup_day_of_week                              as day_of_week,
        case pickup_day_of_week
            when 0 then 'Sunday'
            when 1 then 'Monday'
            when 2 then 'Tuesday'
            when 3 then 'Wednesday'
            when 4 then 'Thursday'
            when 5 then 'Friday'
            when 6 then 'Saturday'
        end                                             as day_name,

        count(*)                                        as total_trips,
        round(avg(trip_distance), 2)                    as avg_distance_miles,
        round(avg(trip_duration_minutes), 1)            as avg_duration_minutes,
        round(sum(total_amount), 2)                     as total_revenue,
        round(avg(total_amount), 2)                     as avg_revenue_per_trip,
        round(avg(tip_pct) * 100, 1)                   as avg_tip_pct

    from trips
    group by 1, 2, 3
)

select * from aggregated
order by day_of_week, hour_of_day
