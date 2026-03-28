-- assert_no_negative_fares.sql
-- Custom singular test: fails if any trips have a negative fare amount.
-- Negative fares indicate data quality issues in the source system.

select
    vendor_id,
    pickup_at,
    fare_amount
from {{ ref('stg_taxi_trips') }}
where fare_amount < 0
