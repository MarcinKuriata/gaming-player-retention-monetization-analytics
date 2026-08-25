# gaming-player-retention-monetization-analytics
End-to-end telemetry analytics: cohort retention, monetization segmentation (ARPU/ARPPU), and statistical A/B testing on 10.6M+ gaming records.
# 🎮 Gaming Player Retention & Monetization A/B Analytics

An end-to-end telemetry analytics project exploring **cohort retention dynamics** and evaluating an **in-game monetization pricing experiment (A/B Test)** across **400,000+ players** and **10M+ activity records**.

---

## Executive Summary & Key Insights

1. **Cohort Retention (D1–D30):**
   * **D1 Retention:** Consistently stabilizes around **1.9% – 2.1%**.
   * **D7 Retention:** Retains **5.5% – 6.0%** of monthly cohorts.
   * **D30 Retention:** Settles around **2.7% – 3.0%** across mature historical cohorts.
   * *Data Ingestion Note:* Right-censored data in the final observation window (September 2020) shows partial D14 and incomplete D30 cycles.

2. **Monetization & A/B Experimentation:**
   * **Conversion Rate ($CR\%$):** Dropped significantly from **0.95%** (Control A) to **0.89%** (Test B) ($\chi^2 \text{ test}, p = 0.0365$).
   * **Revenue Polarization:**
     * **Group A (Control):** Baseline microtransactions ($200–$400) alongside outlier high-spenders (Super Whales up to $37,433).
     * **Group B (Test):** Shifted paywall to a high-tier flat range ($2,000–$4,000), eliminating low-tier conversion while lifting median payer spend.
   * **ARPU Difference:** Mean ARPU uplift ($25.41 vs $26.75) is **statistically non-significant** (Welch's $t$-test, $p = 0.5330$) due to extreme variance among Control group whales.

---

## Tech Stack & Architecture

* **Cloud Data Warehouse:** Google BigQuery (SQL aggregate pipelines, CTEs, Window functions)
* **Statistical Modeling & Validation:** Python (Pandas, NumPy, SciPy — Chi-Square, Mann-Whitney U, Welch's t-test)
* **Interactive Dashboard:** Microsoft Power BI (Star Schema, DAX metrics, Executive KPI views)
* **Version Control:** Git & GitHub Desktop

---

## Repository Structure

```text
├── data/
│   ├── processed/          # Aggregated CSV tables prepared for Power BI
│   └── raw/ (ignored)      # Raw telemetry datasets
├── notebooks/
│   └── 01_player_retention_ab_testing.ipynb  # Statistical hypothesis testing & EDA
├── scripts/                # SQL queries & ETL transformations
└── README.md