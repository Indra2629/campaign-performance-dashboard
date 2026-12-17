WITH monthly AS (
 SELECT date_trunc('month',date)::date AS month_start, SUM(signups) AS signups
 FROM campaign_daily_simulated GROUP BY 1
), comparison AS (
 SELECT *, LAG(signups) OVER (ORDER BY month_start) AS previous_signups FROM monthly
)
SELECT *, ROUND(100.0*(signups-previous_signups)/NULLIF(previous_signups,0),2) AS signup_mom_pct
FROM comparison ORDER BY month_start;
