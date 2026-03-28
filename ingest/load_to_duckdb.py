"""
Load downloaded Parquet files into DuckDB as a raw source table.
Run this after download_data.py.
"""

import os
import duckdb
from pathlib import Path

DATA_DIR = Path("data/raw")
DB_PATH = os.environ.get("DUCKDB_PATH", "taxi.duckdb")


def load_to_duckdb():
    parquet_files = sorted(DATA_DIR.glob("yellow_tripdata_*.parquet"))

    if not parquet_files:
        raise FileNotFoundError(
            f"No parquet files found in {DATA_DIR}. Run download_data.py first."
        )

    print(f"Found {len(parquet_files)} file(s): {[f.name for f in parquet_files]}")

    con = duckdb.connect(DB_PATH)

    # Build glob pattern to read all files at once
    glob_pattern = str(DATA_DIR / "yellow_tripdata_*.parquet")

    con.execute(f"""
        CREATE SCHEMA IF NOT EXISTS raw;

        CREATE OR REPLACE TABLE raw.yellow_taxi_trips AS
        SELECT * FROM read_parquet('{glob_pattern}');
    """)

    count = con.execute("SELECT COUNT(*) FROM raw.yellow_taxi_trips").fetchone()[0]
    print(f"Loaded {count:,} rows into raw.yellow_taxi_trips in {DB_PATH}")

    con.close()


if __name__ == "__main__":
    load_to_duckdb()
