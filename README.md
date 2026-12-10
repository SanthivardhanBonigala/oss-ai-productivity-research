# oss-ai-productivity-research

Empirical panel analysis of AI coding assistant adoption and open-source software maintenance.



markdown



\# AI Coding Assistants \& Open-Source Software Maintenance: A Staggered Difference-in-Differences Analysis



\## Research Question

Does the formal adoption of AI coding assistant workflows (`AGENTS.md`, `.github/copilot-instructions.md`) improve software maintenance speed or reduce bug volume in major open-source ecosystems?



\## Methodology \& Data Pipeline

\* \*\*Sample:\*\* 9,460 closed issues and pull requests across 10 major Python repositories (`pandas`, `transformers`, `langchain`, `scikit-learn`, `django`, `pydantic`, `streamlit`, `fastapi`, `requests`, `flask`), aggregated into \*\*113 repository-month observations\*\*.

\* \*\*Identification Strategy:\*\* Staggered \*\*Two-Way Fixed Effects (TWFE) Difference-in-Differences\*\* exploiting repository-level adoption dates of standardized AI agent configuration files (7 treated repositories vs. 3 never-treated control repositories).

\* \*\*Tech Stack:\*\*

&#x20; \* `01\_data\_collection/` — \*\*Python\*\* (`requests`, `pandas`) scripts querying the GitHub REST API for longitudinal issue/PR trace data and commit histories of AI rule files.

&#x20; \* `02\_database/` — \*\*SQLite\*\* relational schema (`build\_panel.sql`) aggregating raw events into a normalized repository-month panel.

&#x20; \* `03\_econometrics/` — \*\*R\*\* (`fixest`, `modelsummary`, `ggplot2`) scripts estimating TWFE regressions with repository-clustered standard errors and dynamic event-study plots.



\## Key Empirical Findings

1\. \*\*Selection Bias vs. Causal Speed:\*\* Naive OLS suggests AI adoption slows bug resolution (`+3.03\*\*\*`), but adding repository and time fixed effects reduces the coefficient to statistical insignificance (`0.47`, $p > 0.10$), demonstrating that complex repositories were earlier adopters.

2\. \*\*Bug Volume Reduction:\*\* Controlling for monthly pull request throughput and two-way fixed effects ($R^2 = 0.88$), AI workflow adoption is associated with a \*\*-0.66 log-point reduction ($p < 0.10$) in monthly bug reports\*\*.



\## Repository Structure

\* `01\_data\_collection/` — API scrapers and AI config commit detectors.

\* `02\_database/` — SQL panel construction scripts.

\* `03\_econometrics/` — R econometric scripts (`01\_run\_models.R`).

\* `paper/` — Working paper, descriptive statistics (`Table1\_Summary\_Stats.html`), regression results (`Table2\_DiD\_Results.html`), and event study plot (`Figure1\_Event\_Study.png`).



