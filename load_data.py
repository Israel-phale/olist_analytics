import duckdb, glob, os
con = duckdb.connect("dev.duckdb")
con.execute("CREATE SCHEMA IF NOT EXISTS raw;")
files = glob.glob("data/*.csv")
print(f"Found {len(files)} CSV files")
for f in files: t = os.path.basename(f).replace(".csv", "").replace("olist_", "").replace("_dataset", ""); con.execute(f"CREATE OR REPLACE TABLE raw.{t} AS SELECT * FROM read_csv_auto(\"{f}\");"); print(f"Loaded raw.{t}")
con.close()
