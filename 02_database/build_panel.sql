DROP TABLE IF EXISTS repo_monthly_panel;

CREATE TABLE repo_monthly_panel AS
SELECT 
    a.repo,
    a.created_month,
    m.primary_language,
    m.stars,
    m.ai_adopted AS ever_treated,
    m.ai_adoption_month,
    m.ai_config_file,
    -- Total monthly activity metrics
    COUNT(*) AS total_closed_items,
    SUM(a.is_pr) AS monthly_prs_closed,
    SUM(CASE WHEN a.is_pr = 0 THEN 1 ELSE 0 END) AS monthly_issues_closed,
    SUM(a.is_bug) AS monthly_bugs_closed,
    -- Speed metrics (average resolution hours)
    ROUND(AVG(a.resolution_hours), 2) AS avg_resolution_hours,
    ROUND(AVG(CASE WHEN a.is_pr = 1 THEN a.resolution_hours END), 2) AS avg_pr_merge_hours,
    ROUND(AVG(CASE WHEN a.is_bug = 1 THEN a.resolution_hours END), 2) AS avg_bug_fix_hours,
    -- Causal Treatment Indicator: 1 in and after the month the repo adopted AI config files
    CASE 
        WHEN m.ai_adoption_month IS NOT NULL AND a.created_month >= m.ai_adoption_month THEN 1 
        ELSE 0 
    END AS post_ai_adoption
FROM raw_activity a
INNER JOIN repo_metadata m
    ON a.repo = m.repo
GROUP BY 
    a.repo, 
    a.created_month, 
    m.primary_language, 
    m.stars, 
    m.ai_adopted, 
    m.ai_adoption_month, 
    m.ai_config_file
ORDER BY a.repo, a.created_month;
