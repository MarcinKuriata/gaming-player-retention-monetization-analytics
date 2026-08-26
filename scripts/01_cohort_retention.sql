-- =============================================================================
-- Gamelytics: Monthly Cohort Retention Matrix (BigQuery SQL)
-- =============================================================================

WITH user_registrations AS (
    -- 1. Extract unique registration date and cohort month per user
    SELECT
        uid,
        DATE(TIMESTAMP_SECONDS(reg_ts)) AS reg_date,
        DATE_TRUNC(DATE(TIMESTAMP_SECONDS(reg_ts)), MONTH) AS cohort_month
    FROM
        `gamelytics-analysis.gamelytics_gaming.reg_data`
),

user_activity AS (
    -- 2. Extract distinct active login dates per user
    SELECT DISTINCT
        uid,
        DATE(TIMESTAMP_SECONDS(auth_ts)) AS auth_date
    FROM
        `gamelytics-analysis.gamelytics_gaming.auth_data`
),

activity_with_diff AS (
    -- 3. Join activity with registration and compute retention day offset (day_diff)
    SELECT
        r.uid,
        r.reg_date,
        r.cohort_month,
        a.auth_date,
        DATE_DIFF(a.auth_date, r.reg_date, DAY) AS day_diff
    FROM
        user_registrations r
    INNER JOIN
        user_activity a
        ON r.uid = a.uid
    WHERE
        a.auth_date >= r.reg_date -- Sanity check: logins cannot occur before registration
),

cohort_sizes AS (
    -- 4. Calculate total base cohort size for retention percentage denominator
    SELECT
        cohort_month,
        COUNT(DISTINCT uid) AS cohort_size
    FROM
        user_registrations
    GROUP BY
        cohort_month
),

retention_counts AS (
    -- 5. Count active players across key retention intervals (D0, D1, D3, D7, D14, D30)
    SELECT
        cohort_month,
        COUNT(DISTINCT CASE WHEN day_diff = 0 THEN uid END) AS d0_active_users,
        COUNT(DISTINCT CASE WHEN day_diff = 1 THEN uid END) AS d1_active_users,
        COUNT(DISTINCT CASE WHEN day_diff = 3 THEN uid END) AS d3_active_users,
        COUNT(DISTINCT CASE WHEN day_diff = 7 THEN uid END) AS d7_active_users,
        COUNT(DISTINCT CASE WHEN day_diff = 14 THEN uid END) AS d14_active_users,
        COUNT(DISTINCT CASE WHEN day_diff = 30 THEN uid END) AS d30_active_users
    FROM
        activity_with_diff
    GROUP BY
        cohort_month
)

-- 6. Final aggregated table containing user counts and retention percentage metrics
SELECT
    c.cohort_month,
    c.cohort_size,
    r.d0_active_users,
    r.d1_active_users,
    r.d3_active_users,
    r.d7_active_users,
    r.d14_active_users,
    r.d30_active_users,
    -- Retention rate percentages rounded to 2 decimal places
    ROUND(SAFE_DIVIDE(r.d1_active_users, c.cohort_size) * 100, 2) AS retention_rate_d1,
    ROUND(SAFE_DIVIDE(r.d3_active_users, c.cohort_size) * 100, 2) AS retention_rate_d3,
    ROUND(SAFE_DIVIDE(r.d7_active_users, c.cohort_size) * 100, 2) AS retention_rate_d7,
    ROUND(SAFE_DIVIDE(r.d14_active_users, c.cohort_size) * 100, 2) AS retention_rate_d14,
    ROUND(SAFE_DIVIDE(r.d30_active_users, c.cohort_size) * 100, 2) AS retention_rate_d30
FROM
    cohort_sizes c
LEFT JOIN
    retention_counts r
    ON c.cohort_month = r.cohort_month
ORDER BY
    c.cohort_month DESC;