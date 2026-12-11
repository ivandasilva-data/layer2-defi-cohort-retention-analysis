WITH user_activity AS (
    SELECT DISTINCT
        tx_from AS initiating_address,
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
        initiating_address,
        activity_month,
        MIN(activity_month) OVER (PARTITION BY initiating_address) AS cohort_month
    FROM user_activity
),
cohort_metrics AS (
    SELECT 
        cohort_month,
        date_diff('month', cohort_month, activity_month) AS month_number,
        COUNT(DISTINCT initiating_address) AS active_addresses
    FROM user_cohorts
    GROUP BY 1, 2
),
cohort_sizes AS (
    SELECT 
        cohort_month,
        active_addresses AS initial_addresses
    FROM cohort_metrics
    WHERE month_number = 0
)
SELECT 
    cm.cohort_month,
    cs.initial_addresses,
    cm.month_number,
    cm.active_addresses,
    ROUND(cm.active_addresses * 100.0 / cs.initial_addresses, 2) AS retention_rate_pct
FROM cohort_metrics cm
INNER JOIN cohort_sizes cs 
    ON cm.cohort_month = cs.cohort_month
WHERE cm.cohort_month >= TIMESTAMP '2024-01-01'
  AND cm.month_number <= 12
ORDER BY cm.cohort_month ASC, cm.month_number ASC
