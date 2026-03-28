# NYC Taxi Analytics

An end-to-end analytics engineering project using NYC yellow taxi trip data, dbt, DuckDB, and GitHub Actions CI.

## Architecture

```
NYC TLC Parquet Files (public)
        │
        ▼
ingest/download_data.py       # Downloads monthly Parquet files from NYC TLC
        │
        ▼
ingest/load_to_duckdb.py      # Loads raw files into DuckDB (raw.yellow_taxi_trips)
        │
        ▼
models/staging/               # Cleans, renames, filters, adds derived fields
        │
        ▼
models/marts/                 # Business-level aggregations, materialized as tables
        │
        ▼
dbt docs + GitHub Actions CI  # Auto-tests on every push
```

## Models

| Model | Layer | Description |
|---|---|---|
| `stg_taxi_trips` | Staging | Cleans raw trips: filters nulls/zero fares, standardizes column names, adds derived fields |
| `mart_trips_by_hour` | Mart | Trip volume and revenue by hour of day and day of week |
| `mart_revenue_by_zone` | Mart | Revenue and volume aggregated by pickup zone, ranked |
| `mart_tip_analysis` | Mart | Tip patterns by distance bucket and time of day (credit card trips only) |

## Key Findings

- **Peak demand** occurs on Friday and Saturday evenings (8–11 PM), with ~40% higher trip volume vs. weekday midday
- **Airport zones** (JFK, LaGuardia) dominate revenue rankings despite lower trip volume, driven by longer distances
- **Longer trips tip more**: trips over 7 miles average ~22% tip vs. ~16% for under-1-mile trips
- **Morning rush** (6–9 AM) sees the lowest average tip percentages across all distance buckets

## Getting Started

### Prerequisites
- Python 3.11+
- Git

### Setup

```bash
# Clone the repo
git clone https://github.com/yourusername/nyc-taxi-analytics.git
cd nyc-taxi-analytics

# Install dependencies
pip install -r requirements.txt

# Download raw data (Jan–Mar 2024 by default, ~300 MB)
python ingest/download_data.py

# Load into DuckDB
python ingest/load_to_duckdb.py

# Copy dbt profile
mkdir -p ~/.dbt && cp profiles.yml ~/.dbt/profiles.yml

# Run dbt models
dbt run

# Run tests
dbt test

# Generate and serve docs
dbt docs generate
dbt docs serve
```

## CI / CD

GitHub Actions runs `dbt run` and `dbt test` on every push to `main` and on all pull requests. See [`.github/workflows/dbt_ci.yml`](.github/workflows/dbt_ci.yml).

## Data Source

NYC Taxi & Limousine Commission (TLC) trip record data — publicly available at [nyc.gov/tlc](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page).

## Tech Stack

| Tool | Purpose |
|---|---|
| Python | Data ingestion |
| DuckDB | Local analytical warehouse |
| dbt Core | Transformation, testing, documentation |
| GitHub Actions | CI/CD |
