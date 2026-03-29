import os
import pandas as pd
import snowflake.connector
import glob

ACCOUNT = "HMEFEVC-ZUC69317"
USER = "kekoala0105"
PASSWORD = "79quZAnyXCM8Vaw"
DATABASE = "NYC_TAXI"
SCHEMA = "STAGING"
WAREHOUSE = "COMPUTE_WH"

files = sorted(glob.glob("data/raw/yellow_tripdata_*.parquet"))
print(f"Loading {len(files)} file(s)...")

df = pd.concat([pd.read_parquet(f) for f in files])
df.columns = [c.upper() for c in df.columns]
df = df.reset_index(drop=True)
print(f"Total rows: {len(df):,}")

# Save as CSV chunks for reliable loading
os.makedirs("data/tmp", exist_ok=True)
chunk_size = 500_000
chunks = [df[i:i+chunk_size] for i in range(0, len(df), chunk_size)]
print(f"Saving {len(chunks)} chunks...")
for i, chunk in enumerate(chunks):
    chunk.to_csv(f"data/tmp/chunk_{i:03d}.csv", index=False)

conn = snowflake.connector.connect(
    account=ACCOUNT, user=USER, password=PASSWORD,
    database=DATABASE, schema=SCHEMA, warehouse=WAREHOUSE
)
cursor = conn.cursor()

# Create table from first chunk column names
cols = ", ".join([f"{c} VARCHAR" for c in df.columns])
cursor.execute(f"CREATE OR REPLACE TABLE {DATABASE}.{SCHEMA}.RAW_YELLOW_TAXI_TRIPS ({cols})")
print("Table created")

# Stage and load each chunk
cursor.execute("CREATE OR REPLACE STAGE taxi_stage")
for i in range(len(chunks)):
    path = os.path.abspath(f"data/tmp/chunk_{i:03d}.csv")
    cursor.execute(f"PUT file://{path} @taxi_stage AUTO_COMPRESS=TRUE")
    print(f"  Staged chunk {i+1}/{len(chunks)}")

cursor.execute("""
    COPY INTO RAW_YELLOW_TAXI_TRIPS
    FROM @taxi_stage
    FILE_FORMAT = (TYPE = CSV FIELD_OPTIONALLY_ENCLOSED_BY = '"' SKIP_HEADER = 1)
""")
print(f"Loaded into Snowflake successfully")
conn.close()