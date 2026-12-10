WITH user_monthly AS (
    SELECT 
        tx_from AS user_address,
        date_trunc('month', block_time) AS activity_month,
        COUNT(*) AS tx_count,
        SUM(amount_usd) AS volume_usd
    FROM dex.trades
    WHERE blockchain = 'base'
      AND project = 'aerodrome'
      AND block_time >= TIMESTAMP '2024-01-01'
      AND block_time < date_trunc('month', NOW())
      AND amount_usd > 0
    GROUP BY 1, 2
),
user_first_seen AS (
    SELECT 
        user_address,
        activity_month,
        tx_count,
        volume_usd,
        MIN(activity_month) OVER (PARTITION BY user_address) AS first_month
    FROM user_monthly
)
SELECT 
    activity_month,
    CASE 
        WHEN activity_month = first_month THEN 'New User'
        ELSE 'Returning User'
    END AS user_type,
    COUNT(DISTINCT user_address) AS active_users,
    SUM(tx_count) AS total_swaps,
    ROUND(SUM(volume_usd) / 1e9, 2) AS volume_billions_usd
FROM user_first_seen
GROUP BY 1, 2
ORDER BY 1 ASC, 2 ASC
