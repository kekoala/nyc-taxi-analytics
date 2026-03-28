"""
Download NYC TLC Yellow Taxi trip data (Parquet format).
By default downloads Jan–Mar 2024. Adjust MONTHS to pull more.
Data source: https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page
"""

import os
import requests
from pathlib import Path

BASE_URL = "https://d37ci6vzurychx.cloudfront.net/trip-data"
YEAR = 2024
MONTHS = [1, 2, 3]  # Jan, Feb, Mar — add more as needed
DATA_DIR = Path("data/raw")


def download_month(year: int, month: int) -> Path:
    filename = f"yellow_tripdata_{year}-{month:02d}.parquet"
    url = f"{BASE_URL}/{filename}"
    dest = DATA_DIR / filename

    if dest.exists():
        print(f"  Already exists, skipping: {filename}")
        return dest

    print(f"  Downloading {filename}...")
    response = requests.get(url, stream=True, timeout=60)
    response.raise_for_status()

    dest.parent.mkdir(parents=True, exist_ok=True)
    with open(dest, "wb") as f:
        for chunk in response.iter_content(chunk_size=8192):
            f.write(chunk)

    size_mb = dest.stat().st_size / (1024 * 1024)
    print(f"  Saved {filename} ({size_mb:.1f} MB)")
    return dest


if __name__ == "__main__":
    print(f"Downloading NYC taxi data for {YEAR}, months: {MONTHS}")
    for month in MONTHS:
        download_month(YEAR, month)
    print("Download complete.")
