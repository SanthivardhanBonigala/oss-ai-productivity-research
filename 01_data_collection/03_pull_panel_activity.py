import os
import requests
import pandas as pd
import time

GITHUB_TOKEN = os.environ.get("GITHUB_TOKEN", "YOUR_TOKEN_HERE")
HEADERS = {
    "Authorization": f"token {GITHUB_TOKEN}",
    "Accept": "application/vnd.github.v3+json"
}

API_ROOT = "https://" + ".".join(["api", "github", "com"]) + "/repos/"

meta_df = pd.read_csv("data/repo_metadata.csv")
repos = meta_df['repo'].tolist()

records = []

for repo in repos:
    print(f"Pulling 2024-2026 closed issues/PRs for {repo}...")
    # Pull up to 10 pages (1,000 items) per repo to cover pre- and post-adoption months
    for page in range(1, 11):
        url = f"{API_ROOT}{repo}/issues?state=closed&since=2024-01-01T00:00:00Z&per_page=100&page={page}"
        res = requests.get(url, headers=HEADERS)
        if res.status_code != 200 or len(res.json()) == 0:
            break
            
        for item in res.json():
            created = pd.to_datetime(item['created_at'])
            if created < pd.to_datetime("2024-01-01T00:00:00Z"):
                continue
            closed = pd.to_datetime(item['closed_at'])
            resolution_hours = (closed - created).total_seconds() / 3600.0
            is_bug = any('bug' in lbl['name'].lower() for lbl in item.get('labels', []))

            records.append({
                'repo': repo,
                'number': item['number'],
                'created_month': created.strftime('%Y-%m'),
                'resolution_hours': round(resolution_hours, 2),
                'is_bug': int(is_bug),
                'is_pr': int('pull_request' in item)
            })
        time.sleep(0.3)

df = pd.DataFrame(records)
df.to_csv("data/full_github_activity.csv", index=False)
print(f"\nDone! Saved {len(df)} total rows across {df['repo'].nunique()} repos to data/full_github_activity.csv")
