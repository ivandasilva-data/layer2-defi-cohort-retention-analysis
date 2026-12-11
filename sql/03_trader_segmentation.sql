WITH tx_level AS (
    SELECT 
        tx_hash,
        tx_from AS initiating_address,
        date_trunc('month', block_time) AS activity_month,
        COUNT(*) AS trade_hops,
        MAX(amount_usd) AS estimated_tx_volume_usd
    FROM dex.trades
    WHERE blockchain = 'base'
      AND project = 'aerodrome'
      AND block_time >= TIMESTAMP '2024-01-01'
      AND block_time < date_trunc('month', NOW())
      AND amount_usd > 0
    GROUP BY 1, 2, 3
),
address_totals AS (
    SELECT 
        initiating_address,
        COUNT(*) AS unique_txs,
        SUM(trade_hops) AS total_hops,
        SUM(estimated_tx_volume_usd) AS total_volume_usd,
        COUNT(DISTINCT activity_month) AS active_months
    FROM tx_level
    GROUP BY 1
),
segmented AS (
    SELECT 
        CASE 
            WHEN unique_txs = 1 THEN '1. One-Time Address (1 tx)'
            WHEN unique_txs BETWEEN 2 AND 10 THEN '2. Casual Address (2-10 txs)'
            WHEN unique_txs BETWEEN 11 AND 50 THEN '3. Active Address (11-50 txs)'
            ELSE '4. High-Frequency / Automated (>50 txs)'
        END AS address_segment,
        initiating_address,
        unique_txs,
        total_hops,
        total_volume_usd,
        active_months
    FROM address_totals
)
SELECT 
    address_segment,
    COUNT(*) AS address_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_addresses,
    SUM(unique_txs) AS unique_transactions,
    SUM(total_hops) AS dex_trade_records,
    ROUND(SUM(total_volume_usd) / 1e9, 2) AS segment_volume_billions_usd,
    ROUND(SUM(total_volume_usd) * 100.0 / SUM(SUM(total_volume_usd)) OVER (), 2) AS pct_of_volume,
    ROUND(AVG(active_months), 1) AS avg_active_months
FROM segmented
GROUP BY 1
ORDER BY 1 ASC
