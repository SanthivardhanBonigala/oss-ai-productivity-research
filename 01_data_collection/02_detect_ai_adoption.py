import os
import requests
import pandas as pd
import time

GITHUB_TOKEN = os.environ.get("GITHUB_TOKEN", "")
HEADERS = {
    "Authorization": f"token {GITHUB_TOKEN}",
    "Accept": "application/vnd.github.v3+json"
}

API_ROOT = "https://" + ".".join(["api", "github", "com"]) + "/repos/"

# Mix of AI-forward and traditional open-source repositories
REPOS = [
    "pandas-dev/pandas",
    "fastapi/fastapi",
    "huggingface/transformers",
    "langchain-ai/langchain",
    "scikit-learn/scikit-learn",
    "psf/requests",
    "django/django",
    "pallets/flask",
    "pydantic/pydantic",
    "streamlit/streamlit"
]

AI_CONFIG_PATHS = [
    ".cursorrules",
    ".github/copilot-instructions.md",
    "CLAUDE.md",
    "AGENTS.md",
    ".windsurfrules"
]

meta_records = []

for repo in REPOS:
    print(f"Checking metadata & AI adoption for {repo}...")
    repo_res = requests.get(API_ROOT + repo, headers=HEADERS)
    if repo_res.status_code != 200:
        print(f"  Skipping {repo} (status {repo_res.status_code})")
        continue
    info = repo_res.json()

    earliest_ai_date = None
    matched_file = None

    for path in AI_CONFIG_PATHS:
        commits_url = f"{API_ROOT}{repo}/commits?path={path}&per_page=100"
        c_res = requests.get(commits_url, headers=HEADERS)
        if c_res.status_code == 200 and len(c_res.json()) > 0:
            first_commit_date = c_res.json()[-1]['commit']['author']['date'][:10]
            if earliest_ai_date is None or first_commit_date < earliest_ai_date:
                earliest_ai_date = first_commit_date
                matched_file = path
        time.sleep(0.2)

    meta_records.append({
        'repo': repo,
        'primary_language': info.get('language'),
        'stars': info.get('stargazers_count'),
        'repo_created_date': info.get('created_at', '')[:10],
        'ai_adopted': int(earliest_ai_date is not None),
        'ai_adoption_date': earliest_ai_date,
        'ai_adoption_month': earliest_ai_date[:7] if earliest_ai_date else None,
        'ai_config_file': matched_file
    })
    time.sleep(0.3)

meta_df = pd.DataFrame(meta_records)
meta_df.to_csv("data/repo_metadata.csv", index=False)
print("\nDone! Saved metadata & treatment dates to data/repo_metadata.csv")
print(meta_df[['repo', 'stars', 'ai_adopted', 'ai_adoption_month', 'ai_config_file']])
