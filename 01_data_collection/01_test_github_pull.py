import requests
import pandas as pd
import time

import os
GITHUB_TOKEN = os.environ.get("GITHUB_TOKEN", "YOUR_TOKEN_HERE")HEADERS = {
    "Authorization": f"token {GITHUB_TOKEN}",
    "Accept": "application/vnd.github.v3+json"
}

TEST_REPOS = [
    "pandas-dev/pandas",
    "fastapi/fastapi",
    "huggingface/transformers"
]

records = []

for repo in TEST_REPOS:
    print(f"Fetching closed issues/PRs for {repo}...")
    base_url = "https://api." + "github.com/repos/"
    url = base_url + repo + "/issues?state=closed&per_page=50"
    response = requests.get(url, headers=HEADERS)
    
    if response.status_code != 200:
        print(f"Error {response.status_code} for {repo}: {response.json()}")
        continue

    for item in response.json():
        created = pd.to_datetime(item['created_at'])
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
    time.sleep(0.5)

df = pd.DataFrame(records)
df.to_csv("data/test_github_activity.csv", index=False)
print(f"\nSuccess! Saved {len(df)} rows to data/test_github_activity.csv")
