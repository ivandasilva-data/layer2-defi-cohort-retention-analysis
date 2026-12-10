# Aerodrome Finance (Base L2) — User Retention, Cohort Analysis & Trader Segmentation

![Static Badge](https://img.shields.io/badge/SQL-DuneSQL-orange) ![Static Badge](https://img.shields.io/badge/BI-Power_BI-yellow) ![Static Badge](https://img.shields.io/badge/Network-Base_L2-blue)


## Executive Summary
On-chain product and growth analysis of **Aerodrome Finance** on **Base Layer 2** (Jan 2024 – Oct 2026) using **DuneSQL** and **Power BI** to evaluate user retention cohorts, acquisition vs. returning trader dynamics, and Pareto volume concentration across **5.01M unique wallet addresses** and **442M+ swaps ($475.59B total volume)**:

* **Strong Early-Cohort Stickiness:** Across all monthly acquisition cohorts, average **Month-1 retention is 20.61%**, stabilizing at **14.47% in Month 2** and **12.12% in Month 3**. Early 2024 cohorts demonstrated exceptional long-term stickiness (e.g., Jan 2024 retained **27.62% at Month 1** and **19.55% at Month 12**).
* **Returning Users Drive Protocol Volume:** While new users account for the majority of monthly wallet counts during growth surges, returning traders execute more than **2x the swap frequency** and generate up to **3x the monthly USD volume**.
* **Extreme Pareto Concentration:** Out of **5.01M unique traders**, **80.67%** execute 10 or fewer swaps and contribute less than **0.90%** of total volume. Conversely, **Power Users / Automated addresses (`>50 swaps`, 4.99% of users)** generate **97.49% of total DEX volume ($463.65B)** and remain active for an average of **8.6 months**.

---

## Interactive Power BI Dashboard

![Aerodrome Finance Power BI Dashboard](images/dashboard_overview.png)

* **Source File:** [`powerbi/aerodrome_cohort_analysis.pbix`](powerbi/aerodrome_cohort_analysis.pbix)

---

## Key Findings & SQL Queries

### 1. Monthly Acquisition Cohort Retention Matrix
* **Query:** [`sql/01_cohort_retention.sql`](sql/01_cohort_retention.sql)
* Computed first-seen acquisition months (`MIN(activity_month) OVER (PARTITION BY user_address)`) across `dex.trades` on Base to track month-over-month retention rates up to 12 months post-acquisition.

### 2. Growth Dynamics: New vs. Returning Traders
* **Query:** [`sql/02_new_vs_returning.sql`](sql/02_new_vs_returning.sql)
* Classified monthly active traders into `New User` vs. `Returning User` segments, quantifying monthly swap counts and USD volume contributions across market cycles.

### 3. Behavioral Segmentation & Pareto Analysis
* **Query:** [`sql/03_trader_segmentation.sql`](sql/03_trader_segmentation.sql)
* Segmented 5.01M unique addresses by lifetime swap frequency and average active months:

| Trader Segment | Unique Addresses | % of Users | Total Swaps | Volume (USD) | % of Volume | Avg. Active Months |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **1. One-Time Trader (1 swap)** | 1,997,092 | 39.86% | 1,997,092 | $0.54B | 0.11% | 1.0 |
| **2. Casual Trader (2–10 swaps)** | 2,044,828 | 40.81% | 8,505,300 | $3.74B | 0.79% | 1.8 |
| **3. Active Trader (11–50 swaps)** | 718,322 | 14.34% | 16,061,732 | $7.66B | 1.61% | 4.6 |
| **4. Power User / Automated (`>50 swaps`)** | 249,766 | **4.99%** | 415,474,520 | **$463.65B** | **97.49%** | **8.6** |

---

## Tech Stack & Methodological Limitations
* **Query Engine & BI:** DuneSQL (Trino) over decoded `dex.trades` (`blockchain = 'base'`, `project = 'aerodrome'`), exported to **Power BI Desktop** with custom DAX cohort formatting and conditional heatmap scaling.
* **Address-Level Attribution:** Retention and segmentation track unique `tx_from` wallet addresses rather than deduplicated real-world individuals; the `>50 swaps` segment includes both high-frequency human traders and automated MEV/arbitrage routers.
* **Pricing & Filtering:** Analysis includes only swaps with valid positive USD valuations (`amount_usd > 0`) from Jan 1, 2024 through the last completed calendar month.
