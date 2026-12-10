WITH user_activity AS (
    SELECT DISTINCT
        tx_from AS user_address,
        date_trunc('month', block_time) AS activity_month
    FROM dex.trades
    WHERE blockchain = 'base'
      AND project = 'aerodrome'
      AND block_time >= TIMESTAMP '2024-01-01'
      AND block_time < date_trunc('month', NOW())
      AND amount_usd > 0
),
user_cohorts AS (
    SELECT 
        user_address,
        activity_month,
        MIN(activity_month) OVER (PARTITION BY user_address) AS cohort_month
    FROM user_activity
),
cohort_metrics AS (
    SELECT 
        cohort_month,
        date_diff('month', cohort_month, activity_month) AS month_number,
        COUNT(DISTINCT user_address) AS active_users
    FROM user_cohorts
    GROUP BY 1, 2
),
cohort_sizes AS (
    SELECT 
        cohort_month,
        active_users AS initial_users
    FROM cohort_metrics
    WHERE month_number = 0
)
SELECT 
    cm.cohort_month,
    cs.initial_users,
    cm.month_number,
    cm.active_users,
    ROUND(cm.active_users * 100.0 / cs.initial_users, 2) AS retention_rate_pct
FROM cohort_metrics cm
INNER JOIN cohort_sizes cs 
    ON cm.cohort_month = cs.cohort_month
WHERE cm.cohort_month >= TIMESTAMP '2024-01-01'
  AND cm.month_number <= 12
ORDER BY cm.cohort_month ASC, cm.month_number ASC
