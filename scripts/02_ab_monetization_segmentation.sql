-- =============================================================================
-- Gamelytics: A/B Pricing Test Summary & Player Segmentation (BigQuery SQL)
-- =============================================================================

-- 1. High-level A/B test summary: ARPU, ARPPU, Conversion Rate by test variant
SELECT
    testgroup,
    COUNT(DISTINCT user_id) AS total_users,
    COUNT(DISTINCT CASE WHEN revenue > 0 THEN user_id END) AS paying_users,
    COUNT(DISTINCT CASE WHEN revenue = 0 THEN user_id END) AS non_paying_users,
    ROUND(SUM(revenue), 2) AS total_revenue,
    -- Conversion Rate (%)
    ROUND(SAFE_DIVIDE(COUNT(DISTINCT CASE WHEN revenue > 0 THEN user_id END), COUNT(DISTINCT user_id)) * 100, 2) AS conversion_rate_pct,
    -- ARPU: Average Revenue Per User
    ROUND(SAFE_DIVIDE(SUM(revenue), COUNT(DISTINCT user_id)), 2) AS arpu,
    -- ARPPU: Average Revenue Per Paying User
    ROUND(SAFE_DIVIDE(SUM(revenue), COUNT(DISTINCT CASE WHEN revenue > 0 THEN user_id END)), 2) AS arppu
FROM
    `gamelytics-analysis.gamelytics_gaming.ab_test_revenue`
GROUP BY
    testgroup
ORDER BY
    testgroup;

-- 2. Player-level Monetization Segmentation
SELECT
    user_id,
    testgroup,
    revenue,
    CASE 
        WHEN revenue > 0 THEN 1 
        ELSE 0 
    END AS is_payer,
    CASE 
        WHEN revenue = 0 THEN 'Non-Payer'
        WHEN revenue > 0 AND revenue <= 20 THEN 'Minnow ($0-$20)'
        WHEN revenue > 20 AND revenue <= 100 THEN 'Dolphin ($20-$100)'
        WHEN revenue > 100 THEN 'Whale (>$100)'
    END AS monetization_segment
FROM
    `gamelytics-analysis.gamelytics_gaming.ab_test_revenue`;