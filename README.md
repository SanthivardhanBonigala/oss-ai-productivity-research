AI Coding Assistants and Open-Source Software Maintenance



This repository contains my data pipeline and statistical analysis exploring how open-source software projects change after adopting formal AI coding guidelines such as AGENTS.md and .github/copilot-instructions.md.



Overview



As engineering teams increasingly rely on AI coding assistants, an important question for IT management is whether structured AI workflows actually speed up maintenance or reduce bugs in complex codebases. To test this, I collected longitudinal activity data from 10 popular Python repositories (pandas, transformers, langchain, scikit-learn, django, pydantic, streamlit, fastapi, requests, and flask) and compared repositories before and after they introduced AI configuration files against control repositories that had not adopted them.



Data \& Workflow



01\_data\_collection/ (Python): Scripts using requests and pandas to pull 9,460 closed issues and pull requests from the GitHub API alongside commit histories for AI configuration files.



02\_database/ (SQLite): SQL queries (build\_panel.sql) that clean and aggregate raw issue events into a balanced panel of 113 repository-month observations.



03\_econometrics/ (R): Panel regression, event-study, and staggered DiD robustness scripts (01\_run\_models.R and 02\_robustness\_sunab.R) built with fixest, modelsummary, and ggplot2 using repository and month fixed effects.



paper/: Summary statistics (Table1\_Summary\_Stats.html), baseline DiD regression output (Table2\_DiD\_Results.html), Sun and Abraham (2021) robustness estimates (Table3\_Robustness\_SunAbraham.html), event-study visualization (Figure1\_Event\_Study.png), and the full write-up (Working\_Paper.pdf).



Main Takeaways



Project Complexity \& Selection Bias: A naive cross-sectional comparison makes AI adoption appear associated with longer bug-fix times (+3.03\*\*\*), because larger, more complex repositories adopted AI guidelines earlier. Once repository and month fixed effects are included, that gap becomes statistically insignificant (0.47, p > 0.10).



Fewer Monthly Bug Reports: Controlling for monthly pull request volume and two-way fixed effects (R² = 0.88), repositories show a -0.66 log-point drop (p < 0.10) in monthly bug reports after adopting formal AI workflow rules.



Robustness to Staggered Adoption Timing: Re-estimating the models with the Sun and Abraham (2021) interaction-weighted estimator (fixest::sunab() in 02\_robustness\_sunab.R, reported in Table3\_Robustness\_SunAbraham.html) strengthens the monthly bug-reduction estimate to an ATT of -0.85 log-points (SE = 0.4558, p < 0.10, R² = 0.897 across 108 observations), while resolution-speed estimates remain statistically neutral (-0.78, p > 0.10).

