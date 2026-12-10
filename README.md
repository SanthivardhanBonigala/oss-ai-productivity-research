AI Coding Assistants and Open-Source Software Maintenance

This repository contains my data pipeline and statistical analysis exploring how open-source software projects change after adopting formal AI coding guidelines (such as AGENTS.md and .github/copilot-instructions.md).

Overview

As engineering teams increasingly rely on AI coding assistants, an important question for IT management is whether structured AI workflows actually speed up maintenance or reduce bugs in complex codebases. To test this, I collected longitudinal activity data from 10 popular Python repositories (pandas, transformers, langchain, scikit-learn, django, pydantic, streamlit, fastapi, requests, and flask) and compared repositories before and after they introduced AI configuration files against control repositories that had not adopted them.

Data & Workflow

• 01_data_collection/ (Python): Scripts using requests and pandas to pull 9,460 closed issues and pull requests from the GitHub API alongside commit histories for AI configuration files.
• 02_database/ (SQLite): SQL queries (build_panel.sql) that clean and aggregate raw issue events into a balanced panel of 113 repository-month observations.
• 03_econometrics/ (R): Panel regression and event-study scripts (01_run_models.R) built with fixest, modelsummary, and ggplot2 using repository and month fixed effects.
• paper/: Summary statistics (Table1_Summary_Stats.html), regression output (Table2_DiD_Results.html), event-study visualization (Figure1_Event_Study.png), and the full write-up (Working_Paper.pdf).

Main Takeaways

• Project Complexity & Selection Bias: A simple cross-sectional comparison makes it look like AI adoption slows down bug fixes (+3.03***), because larger, more complex repositories were the earliest adopters. Once repository and time fixed effects are included, that difference disappears (0.47, p > 0.10).
• Fewer Monthly Bug Reports: Controlling for monthly pull request volume and two-way fixed effects (R² = 0.88), repositories show a -0.66 log-point drop (p < 0.10) in monthly bug reports after adopting formal AI workflow rules.
