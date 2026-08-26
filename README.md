# 🎮 Gaming Telemetry & Monetization Analytics: Cohort Retention & A/B Experimentation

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
* **Paywall Friction in Variant B:** The test variant eliminated low-cost microtransactions ($200–$400), converting solely at a higher pricing threshold ($2,000–$4,000). While this boosted median payer spend and overall ARPPU, it created entry barriers, resulting in a statistically significant drop in paying player conversion.
* **Super Whale Variance in Variant A:** Group A included extreme outlier "Super Whale" spenders (up to $37,433 per user), which created substantial variance among paying players ($\text{std} = \$9,049.04$). This high variance widened the confidence intervals and prevented the nominal ARPU increase in Group B from reaching statistical significance in Welch's t-test ($p = 0.5330$).

---

## 7. Power BI Dashboards & Visualizations

Interactive executive reporting designed in Microsoft Power BI (Dark UI), connecting pricing experiment metrics with cohort retention behavior:

### Page 1: Monetization & A/B Pricing Experiment
![Monetization & A/B Testing](gamelytics-gaming-bi-analytics/assets/01_monetization_ab_testing_dashboard.png)

### Page 2: Player Lifecycle & Cohort Retention
![Cohort Retention Analytics](gamelytics-gaming-bi-analytics/assets/02_cohort_retention_analytics.png)

* **Interactive File:** [`gamelytics-ab-testing-retention.pbix`](gamelytics-gaming-bi-analytics/gamelytics-ab-testing-retention.pbix)
* **Executive PDF Report:** [`gamelytics-executive-report.pdf`](gamelytics-gaming-bi-analytics/gamelytics-executive-report.pdf)

---

## 8. Business Findings & Strategic Recommendations

### Key Insights
* **A/B Test Outcome:** Variant B increased total revenue by **+5.4%** (+$280K) and lifted ARPPU by **+12.8%** ($3,004 vs $2,664), mainly by consolidating paying players into higher $2k–$4k tiers.
* **Conversion Drop:** However, Variant B caused a statistically significant drop in payer conversion from **0.95% to 0.89%** ($p < 0.05$). Removing entry-level items under $1,000 made it harder for new players to make their first purchase.
* **Cohort Retention:** Retention stabilizes around **2.0% on D1**, **5.8% on D7**, and **2.8% on D30**. The drop in September 2020 reflects incomplete 30-day lifecycle data (right-censoring) rather than a churn spike.

### Product Next Steps
1. **Adopt a Hybrid Pricing Model:** Do not roll out Variant B as-is. Keep the higher-tier $2k–$4k packages from Variant B, but re-introduce entry-level starter packs ($5–$20) from Variant A to protect player conversion elasticity.
2. **Focus on Early Activation (D1–D7):** Optimize onboarding tutorials and first-week progression hooks to secure player engagement before presenting higher-priced paywalls.

---

## 9. Repository Structure

* `data/processed/`: Cleaned aggregate tables prepared for Power BI.
* `gamelytics-gaming-bi-analytics/`: Interactive Power BI `.pbix` model, high-resolution dashboard assets, and executive PDF report.
* `notebooks/01_player_retention_ab_testing.ipynb`: Python exploratory data analysis (EDA) and statistical hypothesis testing ($\chi^2$, Welch's t-test, Mann-Whitney U).
* `scripts/01_cohort_retention.sql`: BigQuery SQL script building the monthly $D_0–D_{30}$ cohort retention matrix.
* `scripts/02_ab_monetization_segmentation.sql`: BigQuery SQL script computing A/B test summary KPIs (ARPU, ARPPU, CR%) and player spending tiers.
* `README.md`: Comprehensive business case study documentation.

```text
├── data/
│   └── processed/                            # Aggregated CSV tables prepared for Power BI
├── gamelytics-gaming-bi-analytics/
│   ├── assets/
│   │   ├── 01_monetization_ab_testing_dashboard.png
│   │   └── 02_cohort_retention_analytics.png
│   ├── gamelytics-ab-testing-retention.pbix  # Power BI interactive report
│   └── gamelytics-executive-report.pdf       # Exported executive PDF report
├── notebooks/
│   └── 01_player_retention_ab_testing.ipynb  # Statistical hypothesis testing & EDA
├── scripts/
│   ├── 01_cohort_retention.sql               # BigQuery SQL for cohort matrix calculations
│   └── 02_ab_monetization_segmentation.sql   # BigQuery SQL for A/B metrics & segmentation
└── README.md                                 # Full project documentation