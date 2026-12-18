-- 06_customer_rfm.sql
-- Purpose: One row per customer with recency, frequency, monetary value,
--          acquisition channel, and location.
-- Rules: excludes Cancelled/Returned items; data cut off at 2026-12-01.
-- Output: analytics.customer_rfm (feeds RFM segments, Phase 3 test, dashboard filters)

CREATE OR REPLACE TABLE `thelook-analysis-ethan.analytics.customer_rfm` AS

WITH params AS (
  SELECT TIMESTAMP('2026-12-01') AS cutoff
),

customer_orders AS (                          -- roll each customer's purchases into one row
  SELECT
    oi.user_id,
    MIN(DATE(oi.created_at))    AS first_order_date,
    MAX(DATE(oi.created_at))    AS last_order_date,
    COUNT(DISTINCT oi.order_id) AS frequency,
    SUM(oi.sale_price)          AS monetary
  FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi, params
  WHERE oi.created_at < params.cutoff
    AND oi.status NOT IN ('Cancelled', 'Returned')
  GROUP BY oi.user_id
)

SELECT
  c.user_id,
  u.traffic_source,
  u.country,
  u.state,
  c.first_order_date,
  c.last_order_date,
  DATE_DIFF(DATE(p.cutoff), c.last_order_date, DAY) AS recency_days,
  c.frequency,
  ROUND(c.monetary, 3)                              AS monetary,
  c.frequency >= 2                                  AS is_repeat_customer
FROM customer_orders AS c
JOIN `bigquery-public-data.thelook_ecommerce.users` AS u
  ON c.user_id = u.id
CROSS JOIN params AS p;
