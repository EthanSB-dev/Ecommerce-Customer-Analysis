-- 04_monthly_kpis.sql
-- Purpose: Monthly revenue, orders, customers, AOV, and month-over-month revenue growth.
-- Rules: excludes Cancelled/Returned items; data cut off at 2026-12-01.
-- Output: analytics.monthly_kpis (feeds the Tableau overview page)

CREATE OR REPLACE TABLE `thelook-analysis-ethan.analytics.monthly_kpis` AS

WITH params AS (
  SELECT TIMESTAMP('2026-12-01') AS cutoff          -- cutoff defined once
),

valid_items AS (                                     -- clean base: one row per sold item
  SELECT oi.order_id, oi.user_id, oi.sale_price, oi.created_at
  FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi, params
  WHERE oi.created_at < params.cutoff
    AND oi.status NOT IN ('Cancelled', 'Returned')
),

monthly AS (                                         -- roll items up to months
  SELECT
    DATE_TRUNC(DATE(created_at), MONTH) AS month,
    SUM(sale_price)                     AS revenue,
    COUNT(DISTINCT order_id)            AS orders,
    COUNT(DISTINCT user_id)             AS customers
  FROM valid_items
  GROUP BY month
)

SELECT
  month,
  ROUND(revenue, 3)          AS revenue,
  orders,
  customers,
  ROUND(revenue / orders, 3) AS aov,
  ROUND(SAFE_DIVIDE(revenue - LAG(revenue) OVER (ORDER BY month),
                    LAG(revenue) OVER (ORDER BY month)), 3) AS revenue_growth_mom
FROM monthly;
