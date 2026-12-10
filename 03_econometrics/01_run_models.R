lib <- file.path(Sys.getenv("USERPROFILE"), "AppData", "Local", "R", "win-library", "4.6")
.libPaths(c(lib, .libPaths()))

library(fixest)
library(modelsummary)
library(dplyr)
library(ggplot2)

# 1. Load clean panel dataset built in SQLite
panel <- read.csv("data/repo_monthly_panel.csv")

# 2. Construct log-transformed outcomes & relative event-time for Event Study
panel <- panel %>%
  mutate(
    log_bug_fix_hours = log(avg_bug_fix_hours + 1),
    log_pr_merge_hours = log(avg_pr_merge_hours + 1),
    log_prs_closed = log(monthly_prs_closed + 1),
    log_bugs_closed = log(monthly_bugs_closed + 1),
    # Convert YYYY-MM strings to sequential integer month index
    ym_num = as.numeric(substr(created_month, 1, 4)) * 12 + as.numeric(substr(created_month, 6, 7)),
    adopt_num = ifelse(is.na(ai_adoption_month) | ai_adoption_month == "", 
                       NA, 
                       as.numeric(substr(ai_adoption_month, 1, 4)) * 12 + as.numeric(substr(ai_adoption_month, 6, 7))),
    # Relative month to AI adoption (-1 is the baseline month right before adoption; 999 = never treated)
    rel_month = ifelse(is.na(adopt_num), 999, ym_num - adopt_num)
  )

# 3. Generate Table 1: Summary Statistics
datasummary(
  (`Total Closed Items` = total_closed_items) +
  (`Monthly PRs Closed` = monthly_prs_closed) +
  (`Monthly Bugs Closed` = monthly_bugs_closed) +
  (`Avg Bug Fix Hours` = avg_bug_fix_hours) +
  (`Avg PR Merge Hours` = avg_pr_merge_hours) +
  (`Post AI Adoption (0/1)` = post_ai_adoption) ~ N + Mean + SD + Min + Median + Max,
  data = panel,
  title = "Table 1: Descriptive Statistics (Repository-Month Panel)",
  output = "paper/Table1_Summary_Stats.html"
)

# 4. Estimate Progressive Econometric Models (Two-Way Fixed Effects DiD)
# Model 1: Baseline OLS (Bug Fix Speed)
m1 <- feols(log_bug_fix_hours ~ post_ai_adoption, data = panel)

# Model 2: Two-Way Fixed Effects (Repo FE + Month FE) on Bug Fix Speed
m2 <- feols(log_bug_fix_hours ~ post_ai_adoption | repo + created_month,
            cluster = ~repo, data = panel)

# Model 3: TWFE Controlling for Monthly PR Workload
m3 <- feols(log_bug_fix_hours ~ post_ai_adoption + log_prs_closed | repo + created_month,
            cluster = ~repo, data = panel)

# Model 4: TWFE Effect on Monthly Bug Volume (Technical Debt / Quality Channel)
m4 <- feols(log_bugs_closed ~ post_ai_adoption + log_prs_closed | repo + created_month,
            cluster = ~repo, data = panel)

# Export Table 2: Publication-Style Regression Table
modelsummary(
  list(
    "(1) OLS Bug Speed" = m1,
    "(2) TWFE Bug Speed" = m2,
    "(3) TWFE + Controls" = m3,
    "(4) TWFE Bug Volume" = m4
  ),
  coef_rename = c(
    "post_ai_adoption" = "Post AI Adoption",
    "log_prs_closed" = "Log Monthly PRs"
  ),
  stars = c('*' = 0.1, '**' = 0.05, '***' = 0.01),
  gof_omit = "IC|Log|Adj|Pseudo",
  title = "Table 2: Impact of AI Coding Assistant Adoption on Software Maintenance",
  output = "paper/Table2_DiD_Results.html"
)

# Print regression summary directly to terminal so we can interpret your findings
print(etable(m1, m2, m3, m4))

# 5. Estimate & Save Event Study Plot (Dynamic Treatment Effects)
es_model <- feols(log_bug_fix_hours ~ i(rel_month, ever_treated, ref = c(-1, 999)) + log_prs_closed | repo + created_month,
                  cluster = ~repo, data = panel)

png("paper/Figure1_Event_Study.png", width = 2400, height = 1500, res = 300)
iplot(es_model,
      xlab = "Months Relative to AI Assistant Adoption (t = 0)",
      ylab = "Effect on Log Bug Resolution Hours",
      main = "Event Study: Bug Resolution Speed Before & After AI Adoption")
abline(h = 0, lty = 2, col = "gray40")
dev.off()

print("Success! Generated Table 1, Table 2, and Figure 1 inside the paper/ folder.")
