# Aerodrome Finance (Base L2) — User Retention, Cohort Analysis & Address Segmentation

![Static Badge](https://img.shields.io/badge/SQL-DuneSQL-orange) ![Static Badge](https://img.shields.io/badge/BI-Power_BI-yellow) ![Static Badge](https://img.shields.io/badge/Network-Base_L2-blue)

## Executive Summary
On-chain product and growth analysis of **Aerodrome Finance** on **Base Layer 2** (Jan 2024 – Nov 2026) using **DuneSQL** and **Power BI** to evaluate address retention cohorts, acquisition vs. returning address dynamics, and transaction-level Pareto concentration across **5.01M unique initiating addresses (`tx_from`)**, **356.58M unique transactions (`tx_hash`)**, and **$446.20B in deduplicated swap volume** (**442.04M total `dex.trades` pool-hop records**):

* **Strong Early-Cohort Stickiness:** Across all monthly acquisition cohorts, unweighted average **Month-1 retention across cohorts is 20.61%**, stabilizing at **14.47% in Month 2** and **12.12% in Month 3**. Early 2024 cohorts demonstrated sustained long-term stickiness (e.g., Jan 2024 retained **27.62% at Month 1** and **19.55% at Month 12**).
* **Returning Addresses Drive Protocol Volume:** While newly acquired addresses drive monthly onboarding spikes, returning addresses execute higher transaction frequencies and generate the majority of recurring monthly USD swap volume.
* **Extreme Pareto Concentration:** Out of **5.01M unique initiating addresses**, **45.76%** execute only 1 unique transaction and **83.87%** execute 10 or fewer transactions (accounting for **1.02%** of total USD volume). Conversely, **High-Frequency / Automated addresses (`>50 txs`, 3.84% of addresses)** generate **97.31% of total DEX volume ($434.19B)** across **333.09M unique transactions** and remain active for an average of **9.0 months**.

---

## Interactive Power BI Dashboard

### 1. Acquisition Cohort Retention Matrix
![Monthly Acquisition Cohort Retention Matrix](images/01_cohort_heatmap.png)

### 2. Monthly Growth: New vs. Returning Addresses
![Monthly Active Traders: New vs. Returning Addresses](images/02_monthly_growth.png)

### 3. Behavioral Segmentation & Pareto Concentration
![Trader Concentration by Segment](images/03_pareto_segmentation.png)

* **Interactive Source File:** [`powerbi/aerodrome_cohort_analysis.pbix`](powerbi/aerodrome_cohort_analysis.pbix)

---

## Key Findings & SQL Queries

### 1. Monthly Acquisition Cohort Retention Matrix
* **Query:** [`sql/01_cohort_retention.sql`](sql/01_cohort_retention.sql)
* Computed first-seen acquisition months (`MIN(activity_month) OVER (PARTITION BY initiating_address)`) across `dex.trades` on Base to track month-over-month retention rates up to 12 months post-acquisition.

### 2. Growth Dynamics: New vs. Returning Addresses
* **Query:** [`sql/02_new_vs_returning.sql`](sql/02_new_vs_returning.sql)
* Aggregated activity at the unique transaction level (`tx_hash`) before classifying monthly active addresses into `New Address` vs. `Returning Address` segments, comparing unique transactions, `dex.trades` pool hops, and deduplicated USD volume.

### 3. Behavioral Segmentation & Pareto Analysis
* **Query:** [`sql/03_trader_segmentation.sql`](sql/03_trader_segmentation.sql)
* Segmented 5.01M unique initiating addresses by lifetime unique transaction count (`COUNT(DISTINCT tx_hash)`) and average active months:

| Address Segment | Unique Addresses | % of Addresses | Unique Txs (`tx_hash`) | `dex.trades` Records (Hops) | Deduplicated Volume (USD) | % of Volume | Avg. Active Months |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **1. One-Time Address (1 tx)** | 2,292,664 | 45.76% | 2,292,664 | 2,733,294 | $0.91B | 0.20% | 1.0 |
| **2. Casual Address (2–10 txs)** | 1,909,155 | 38.11% | 7,759,666 | 10,008,171 | $3.67B | 0.82% | 2.0 |
| **3. Active Address (11–50 txs)** | 615,643 | 12.29% | 13,434,684 | 17,579,385 | $7.43B | 1.66% | 5.2 |
| **4. High-Frequency / Automated (`>50 txs`)** | 192,546 | **3.84%** | 333,091,596 | 411,717,794 | **$434.19B** | **97.31%** | **9.0** |

---

## Tech Stack & Methodological Limitations
* **Query Engine & BI:** DuneSQL (Trino) over decoded `dex.trades` (`blockchain = 'base'`, `project = 'aerodrome'`), exported to **Power BI Desktop** with custom DAX cohort formatting and conditional heatmap scaling.
* **Multi-Hop Deduplication (`tx_hash` vs. Pool Hops):** Because `dex.trades` records one row per liquidity pool hop in routed swaps, Queries 2 and 3 pre-aggregate by `tx_hash` using `MAX(amount_usd)` to prevent double-counting routed swap volume while reporting both `unique_transactions` (`356.58M`) and raw `dex_trade_records` (`442.04M`).
* **Address-Level Attribution (`tx_from`):** Retention and segmentation track initiating `tx_from` addresses rather than deduplicated real-world individuals; the `>50 txs` tier encompasses both active human traders and automated arbitrage/MEV bots, while smart-account/relayer flows may group multiple end-users behind a single `tx_from` address.
* **Pricing & Date Window:** Analysis includes swaps with valid positive USD valuations (`amount_usd > 0`) from Jan 1, 2024 through the last completed calendar month (`block_time < date_trunc('month', NOW())`).
