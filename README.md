<<<<<<< HEAD
# 🎮 Gaming Telemetry & Monetization Analytics: Cohort Retention & A/B Experimentation
=======
# 🎮 Gaming Player Retention & Monetization A/B Analytics
>>>>>>> 3f3bf76b09782ad3e1969b6f3487b9ccab9f69a7

## 1. Project Overview & Business Scenario
This project analyzes player lifecycle dynamics and in-game monetization performance for a free-to-play mobile gaming title. The objective is to evaluate long-term player retention through cohort analysis and assess the financial and behavioral impact of a major pricing/offer structure change introduced via an A/B test.

---

## 2. Business Objectives & Research Questions
* **Cohort Retention:** How do historical cohorts perform across critical engagement milestones (D1, D3, D7, D14, D30)? Are engagement rates stable over time?
* **A/B Pricing Experiment:** Did the newly introduced premium pricing tier in Test Group B outperform the baseline pricing in Control Group A?
* **Conversion vs. Spend:** How does the shift in monetization strategy affect the player Conversion Rate (CR%) versus Average Revenue Per User (ARPU) and Average Revenue Per Paying User (ARPPU)?
* **Statistical Significance:** Are observed changes in payer conversion and revenue distributions statistically significant or attributable to random variance?

---

## 3. Data Architecture & Dataset Overview
The analysis operates on three core telemetry datasets:

| Dataset | Granularity | Key Fields | Description |
| :--- | :--- | :--- | :--- |
| **`reg_data`** | 1 row per player registration | `reg_ts`, `uid` | Unix timestamp of initial account creation and unique player ID. |
| **`auth_data`** | 1 row per login session | `auth_ts`, `uid` | Multi-million telemetry log tracking historical login timestamps. |
| **`ab_test_revenue`** | 1 row per experimental participant | `user_id`, `revenue`, `testgroup` | A/B test variant assignment (`a` = Control, `b` = Test) and total spending. |

---

## 4. Data Processing & Pipeline Architecture

<<<<<<< HEAD
The end-to-end data workflow follows modern analytics engineering standards:
* **Raw Storage:** Google Cloud Storage (Bucket ingestion for large CSV files).
* **Data Warehouse (SQL):** Google BigQuery for timestamp normalization, cohort offset calculations, and metric aggregation.
* **Statistical Analysis (Python):** VS Code / Jupyter environment utilizing SciPy, NumPy, and Pandas for hypothesis testing.
* **Business Intelligence:** Microsoft Power BI dashboard model with custom DAX measures.

### Data Cleaning & Sanity Checks:
* **Timestamp Normalization:** Converted raw Unix epoch seconds (`reg_ts`, `auth_ts`) into standard calendar `DATE` formats.
* **Integrity Constraints:** Enforced non-negative time deltas (`auth_date >= reg_date`) to prevent telemetry logging anomalies.
* **Session Deduplication:** Extracted distinct daily active players (`SELECT DISTINCT uid, auth_date`) to avoid skewed multi-session counts within single 24-hour cycles.
* **Right-Censoring Treatment:** Identified and isolated the partial observation window (September 2020) to prevent misinterpreting incomplete 30-day lifecycle metrics as genuine churn.

---

## 5. Analytical Workflow & Methodology

### Step 1: SQL Cohort Retention Matrix (Google BigQuery)
* Calculated registration cohorts using `DATE_TRUNC(reg_date, MONTH)`.
* Measured retention offsets using `DATE_DIFF(auth_date, reg_date, DAY)`.
* Built a conditional aggregation pipeline generating D0, D1, D3, D7, D14, and D30 user counts and retention rates.

### Step 2: Statistical Hypothesis Testing (Python)
* **Conversion Rate Independence:** Evaluated categorical payer proportions using a 2x2 Pearson Chi-Square ($\chi^2$) Test of Independence.
* **Payer Spend Distribution:** Analyzed non-normal, skewed spend distributions via the non-parametric Mann-Whitney U Test.
* **Overall ARPU Comparison:** Evaluated total per-user revenue across groups using Welch's t-test (accommodating unequal variances).

---

## 6. Key Findings & Empirical Results

### A. A/B Test Summary Metrics

| Metric | Group A (Control) | Group B (Test) | Absolute Lift | Relative Lift | Statistical Test | p-value | Significance ($\alpha = 0.05$) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Sample Size ($N$)** | 202,103 | 202,667 | +564 | - | - | - | - |
| **Paying Users** | 1,928 | 1,805 | -123 | -6.38% | - | - | - |
| **Conversion Rate ($CR\%$)** | **0.95%** | **0.89%** | -0.06 pp | **-6.32%** | Chi-Square ($\chi^2$) | **0.0365** | **Statistically Significant** |
| **ARPPU** | $2,664.00 | $3,003.66 | +$339.66 | **+12.75%** | Mann-Whitney U | **< 0.0001** | **Statistically Significant** |
| **ARPU** | $25.41 | $26.75 | +$1.34 | **+5.27%** | Welch's $t$-test | **0.5330** | **Not Significant** |

### B. Behavioral Insights & Distribution Anomalies
* **Paywall Friction in Variant B:** The test variant eliminated low-cost microtransactions ($200–$400), converting solely at a higher pricing threshold ($2,000–$4,000). While this boosted median payer spend, it created conversion friction, causing a statistically significant drop in overall paying player count.
* **Super Whale Polarization in Variant A:** Group A contained outlier "Super Whale" spenders (up to $37,433 per user), resulting in massive sample variance ($\text{std} = 9,049.04$) and preventing the higher nominal ARPU of Group B from achieving statistical significance.

---

## 7. Business Recommendations & Product Strategy
1. **Do Not Roll Out Variant B Globally as a Direct Replacement:** Purely replacing accessible starter bundles with high-tier packs damages the top-of-funnel monetization conversion.
2. **Hybrid Monetization Strategy:** Retain low-barrier microtransactions ($200–$400) for introductory conversions while packaging the premium items ($2,000–$4,000) as progressive late-game milestone offers.
3. **Cohort Activation Interventions:** Because D1 retention stabilizes near 2.0% and D7 near 5.8%, onboarding tutorials and push notifications should prioritize first-week progression hooks before offering premium bundles.

---

## 8. Repository Structure

* `data/processed/`: Clean, aggregated tables prepared for Power BI.
* `data/raw/`: Local directory for source CSV telemetry datasets (excluded via `.gitignore`).
* `notebooks/01_player_retention_ab_testing.ipynb`: End-to-end Python EDA, segmentation logic, and statistical hypothesis testing.
* `scripts/01_cohort_retention.sql`: Production-ready BigQuery SQL script for cohort matrix generation.
* `README.md`: Comprehensive business case study documentation.
=======
```text
├── data/
│   ├── processed/          # Aggregated CSV tables prepared for Power BI
│   └── raw/ (ignored)      # Raw telemetry datasets
├── notebooks/
│   └── 01_player_retention_ab_testing.ipynb  # Statistical hypothesis testing & EDA
├── scripts/                # SQL queries & ETL transformations
└── README.md
>>>>>>> 3f3bf76b09782ad3e1969b6f3487b9ccab9f69a7
