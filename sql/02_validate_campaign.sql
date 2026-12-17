-- 1. Check row count and date coverage.
SELECT
    COUNT(*) AS row_count,
    COUNT(DISTINCT date) AS date_count,
    MIN(date) AS first_date,
    MAX(date) AS last_date,
    COUNT(DISTINCT channel_id) AS channel_count,
    COUNT(DISTINCT campaign_id) AS campaign_count
FROM campaign_daily_simulated;

-- 2. Reconcile Power BI's unfiltered overview cards.
-- Rates here are percentage points, for example 3.5 means 3.5%.
SELECT
    SUM(impressions) AS impressions,
    SUM(clicks) AS clicks,
    SUM(signups) AS signups,
    ROUND(SUM(spend_inr), 2) AS spend_inr,
    ROUND(100.0 * SUM(clicks) / NULLIF(SUM(impressions), 0), 2) AS ctr_pct,
    ROUND(100.0 * SUM(signups) / NULLIF(SUM(clicks), 0), 2) AS signup_conversion_pct,
    ROUND(1.0 * SUM(spend_inr) / NULLIF(SUM(signups), 0), 2) AS cost_per_signup_inr
FROM campaign_daily_simulated;

-- 3. Reconcile the channel comparison. This same query can test a slicer.
-- Uncomment WHERE to compare July and Free Trial in Power BI.
SELECT
    channel,
    SUM(impressions) AS impressions,
    SUM(clicks) AS clicks,
    SUM(signups) AS signups,
    ROUND(SUM(spend_inr), 2) AS spend_inr,
    ROUND(100.0 * SUM(clicks) / NULLIF(SUM(impressions), 0), 2) AS ctr_pct,
    ROUND(100.0 * SUM(signups) / NULLIF(SUM(clicks), 0), 2) AS signup_conversion_pct,
    ROUND(1.0 * SUM(spend_inr) / NULLIF(SUM(signups), 0), 2) AS cost_per_signup_inr
FROM campaign_daily_simulated
-- WHERE date >= '2026-07-01' AND date < '2026-08-01' AND campaign_id = 102
GROUP BY channel
ORDER BY signups DESC, channel;
