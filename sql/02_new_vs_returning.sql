WITH tx_level AS (
    SELECT 
        tx_hash,
        tx_from AS user_address,
        date_trunc('month', block_time) AS activity_month,
        COUNT(*) AS trade_hops,
        MAX(amount_usd) AS tx_volume_usd
    FROM dex.trades
    WHERE blockchain = 'base'
      AND project = 'aerodrome'
      AND block_time >= TIMESTAMP '2024-01-01'
      AND block_time < date_trunc('month', NOW())
      AND amount_usd > 0
    GROUP BY 1, 2, 3
),
user_monthly AS (
    SELECT 
        user_address,
        activity_month,
        COUNT(*) AS unique_txs,
        SUM(trade_hops) AS total_hops,
        SUM(tx_volume_usd) AS volume_usd
    FROM tx_level
    GROUP BY 1, 2
),
user_first_seen AS (
    SELECT 
        user_address,
        activity_month,
        unique_txs,
        total_hops,
        volume_usd,
        MIN(activity_month) OVER (PARTITION BY user_address) AS first_month
    FROM user_monthly
)
SELECT 
    activity_month,
    CASE 
        WHEN activity_month = first_month THEN 'New Address'
        ELSE 'Returning Address'
    END AS user_type,
    COUNT(DISTINCT user_address) AS active_addresses,
    SUM(unique_txs) AS unique_transactions,
    SUM(total_hops) AS dex_trade_records,
    ROUND(SUM(volume_usd) / 1e9, 2) AS volume_billions_usd
FROM user_first_seen
GROUP BY 1, 2
ORDER BY 1 ASC, 2 ASC
