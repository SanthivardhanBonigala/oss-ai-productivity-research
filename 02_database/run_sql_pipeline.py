import sqlite3
import pandas as pd

# 1. Connect to (or create) SQLite database
conn = sqlite3.connect("data/oss_research.db")

# 2. Load raw CSVs into SQL tables
activity_df = pd.read_csv("data/full_github_activity.csv")
meta_df = pd.read_csv("data/repo_metadata.csv")

activity_df.to_sql("raw_activity", conn, if_exists="replace", index=False)
meta_df.to_sql("repo_metadata", conn, if_exists="replace", index=False)
print("Loaded raw tables into SQLite database: data/oss_research.db")

# 3. Read and execute your SQL script
with open("02_database/build_panel.sql", "r") as f:
    sql_script = f.read()

conn.executescript(sql_script)

# 4. Export the final panel table to CSV for R econometric modeling
panel_df = pd.read_sql_query("SELECT * FROM repo_monthly_panel", conn)
panel_df.to_csv("data/repo_monthly_panel.csv", index=False)

conn.close()
print(f"Success! Built repo_monthly_panel with {len(panel_df)} repo-month observations.")
print(panel_df.head(10))
