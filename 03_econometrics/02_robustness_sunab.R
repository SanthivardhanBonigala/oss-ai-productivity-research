# Load packages from personal user library
lib <- file.path(Sys.getenv("USERPROFILE"), "AppData", "Local", "R", "win-library", "4.6")
.libPaths(c(lib, .libPaths()))

library(fixest)
library(modelsummary)
library(dplyr)

# 1. Load clean panel dataset
panel <- read.csv("data/repo_monthly_panel.csv")

# 2. Construct numeric period and cohort variables for sunab()
# Note: Never-treated control repos get cohort = 100000 (larger than any observed period)
panel <- panel %>%
  mutate(
    log_bug_fix_hours = log(avg_bug_fix_hours + 1),
    log_resolution_hours = log(avg_resolution_hours + 1),
    log_prs_closed = log(monthly_prs_closed + 1),
    log_bugs_closed = log(monthly_bugs_closed + 1),
    ym_num = as.numeric(substr(created_month, 1, 4)) * 12 + as.numeric(substr(created_month, 6, 7)),
    adopt_num = ifelse(
      is.na(ai_adoption_month) | ai_adoption_month == "",
      100000,
      as.numeric(substr(ai_adoption_month, 1, 4)) * 12 + as.numeric(substr(ai_adoption_month, 6, 7))
    )
  )

# 3. Estimate Sun & Abraham (2021) Heterogeneity-Robust Staggered DiD Models
# Model A: Overall Resolution Speed (all 113 observations)
sa_all_speed <- feols(
  log_resolution_hours ~ sunab(adopt_num, ym_num) + log_prs_closed | repo + ym_num,
  cluster = ~repo,
  data = panel
)

# Model B: Bug-Specific Resolution Speed
sa_bug_speed <- feols(
  log_bug_fix_hours ~ sunab(adopt_num, ym_num) + log_prs_closed | repo + ym_num,
  cluster = ~repo,
  data = panel
)

# Model C: Monthly Bug Volume (all 113 observations)
sa_bugs <- feols(
  log_bugs_closed ~ sunab(adopt_num, ym_num) + log_prs_closed | repo + ym_num,
  cluster = ~repo,
  data = panel
)

# 4. Print Overall Average Treatment Effect on the Treated (ATT) to terminal
print("=== SUN & ABRAHAM (2021) AGGREGATED ATT RESULTS ===")
print(etable(
  summary(sa_all_speed, agg = "ATT"),
  summary(sa_bug_speed, agg = "ATT"),
  summary(sa_bugs, agg = "ATT")
))

# 5. Export Table 3: Robustness Check Table
modelsummary(
  list(
    "(1) SA All Speed" = summary(sa_all_speed, agg = "ATT"),
    "(2) SA Bug Speed" = summary(sa_bug_speed, agg = "ATT"),
    "(3) SA Bug Volume" = summary(sa_bugs, agg = "ATT")
  ),
  coef_rename = c("ATT" = "Sun-Abraham ATT (Post AI)", "log_prs_closed" = "Log Monthly PRs"),
  stars = c('*' = 0.1, '**' = 0.05, '***' = 0.01),
  gof_omit = "IC|Log|Adj|Pseudo",
  title = "Table 3: Staggered DiD Robustness Check (Sun & Abraham 2021 Estimator)",
  output = "paper/Table3_Robustness_SunAbraham.html"
)

print("Success! Saved Table3_Robustness_SunAbraham.html inside paper/")
