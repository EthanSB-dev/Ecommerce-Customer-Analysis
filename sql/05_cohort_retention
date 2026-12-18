-- 05_cohort_retention.sql
-- Purpose: Monthly customer retention by first-purchase cohort.
-- Rules: excludes Cancelled/Returned items; data cut off at 2026-12-01.
-- Output: analytics.cohort_retention (feeds the Tableau cohort heatmap)

CREATE OR REPLACE TABLE `thelook-analysis-ethan.analytics.cohort_retention` AS

WITH params AS (
  SELECT TIMESTAMP('2026-12-01') AS cutoff
),

customer_months AS (                       -- one row per customer per month they bought
  SELECT DISTINCT
    oi.user_id,
    DATE_TRUNC(DATE(oi.created_at), MONTH) AS order_month
  FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi, params
  WHERE oi.created_at < params.cutoff
    AND oi.status NOT IN ('Cancelled', 'Returned')
),

with_cohort AS (                           -- tag each row with the customer's first month
  SELECT
    user_id,
    order_month,
    MIN(order_month) OVER (PARTITION BY user_id) AS cohort_month
  FROM customer_months
),

cohort_activity AS (                       -- count active customers per cohort per month offset
  SELECT
    cohort_month,
    DATE_DIFF(order_month, cohort_month, MONTH) AS months_since_first,
    COUNT(DISTINCT user_id)                     AS active_customers
  FROM with_cohort
  GROUP BY cohort_month, months_since_first
),

with_size AS (                             -- month 0 count = cohort size
  SELECT
    *,
    FIRST_VALUE(active_customers) OVER (
      PARTITION BY cohort_month ORDER BY months_since_first
    ) AS cohort_size
  FROM cohort_activity
)

SELECT
  cohort_month,
  months_since_first,
  active_customers,
  cohort_size,
  ROUND(active_customers / cohort_size, 3) AS retention_rate
FROM with_size;
