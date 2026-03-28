-- mart_revenue_by_zone.sql
-- Aggregates trip volume and revenue by pickup location zone.
-- Identifies highest-value pickup zones across the city.

with trips as (
    select * from {{ ref('stg_taxi_trips') }}
),

by_zone as (
    select
        pickup_location_id,

        count(*)                                        as total_trips,
        round(sum(total_amount), 2)                     as total_revenue,
        round(avg(total_amount), 2)                     as avg_revenue_per_trip,
        round(avg(trip_distance), 2)                    as avg_distance_miles,
        round(avg(trip_duration_minutes), 1)            as avg_duration_minutes,
        round(avg(tip_pct) * 100, 1)                   as avg_tip_pct,

        -- revenue rank across all zones
        rank() over (order by sum(total_amount) desc)   as revenue_rank,
        rank() over (order by count(*) desc)            as volume_rank

    from trips
    group by 1
)

select * from by_zone
order by revenue_rank
