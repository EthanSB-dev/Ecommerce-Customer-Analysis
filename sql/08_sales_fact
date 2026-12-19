-- 08_sales_fact.sql
-- Purpose: Item-level sales table for the Tableau dashboard (category, region, date filters).
-- Grain: one row per sold item, so Tableau can count distinct orders correctly under any filter.
-- Rules: excludes Cancelled/Returned items; data cut off at 2026-12-01.
-- Output: analytics.sales_fact

CREATE OR REPLACE TABLE `thelook-analysis-ethan.analytics.sales_fact` AS

WITH params AS (
  SELECT TIMESTAMP('2026-12-01') AS cutoff
)

SELECT
  oi.order_id,
  oi.user_id,
  DATE(oi.created_at)              AS order_date,
  p.category,
  u.country,
  ROUND(oi.sale_price, 3)          AS sale_price,
  ROUND(oi.sale_price - p.cost, 3) AS gross_profit
FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
JOIN `bigquery-public-data.thelook_ecommerce.products` AS p
  ON oi.product_id = p.id
JOIN `bigquery-public-data.thelook_ecommerce.users` AS u
  ON oi.user_id = u.id
CROSS JOIN params
WHERE oi.created_at < params.cutoff
  AND oi.status NOT IN ('Cancelled', 'Returned');
