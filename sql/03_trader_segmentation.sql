WITH user_totals AS (
    SELECT 
        tx_from AS user_address,
        COUNT(*) AS total_swaps,
        SUM(amount_usd) AS total_volume_usd,
        COUNT(DISTINCT date_trunc('month', block_time)) AS active_months
    FROM dex.trades
    WHERE blockchain = 'base'
      AND project = 'aerodrome'
      AND block_time >= TIMESTAMP '2024-01-01'
      AND block_time < date_trunc('month', NOW())
      AND amount_usd > 0
    GROUP BY 1
),
segmented AS (
    SELECT 
        CASE 
            WHEN total_swaps = 1 THEN '1. One-Time Trader (1 swap)'
            WHEN total_swaps BETWEEN 2 AND 10 THEN '2. Casual Trader (2-10 swaps)'
            WHEN total_swaps BETWEEN 11 AND 50 THEN '3. Active Trader (11-50 swaps)'
            ELSE '4. Power User / Automated (>50 swaps)'
        END AS trader_segment,
        user_address,
        total_swaps,
        total_volume_usd,
        active_months
    FROM user_totals
)
SELECT 
    trader_segment,
    COUNT(*) AS user_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_users,
    SUM(total_swaps) AS segment_swaps,
    ROUND(SUM(total_volume_usd) / 1e9, 2) AS segment_volume_billions_usd,
    ROUND(SUM(total_volume_usd) * 100.0 / SUM(SUM(total_volume_usd)) OVER (), 2) AS pct_of_volume,
    ROUND(AVG(active_months), 1) AS avg_active_months
FROM segmented
GROUP BY 1
ORDER BY 1 ASC
