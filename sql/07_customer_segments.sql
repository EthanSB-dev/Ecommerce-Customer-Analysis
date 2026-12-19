-- 07_customer_segments.sql
-- Purpose: RFM scores and named segments per customer.
-- Method: Recency and Monetary scored 1-5 by quintile (NTILE);
--         Frequency uses raw order count (1-4) because 70% of customers
--         have exactly one order, which makes quintiles unreliable.
-- Input:  analytics.customer_rfm
-- Output: analytics.customer_segments (feeds Tableau customer page)

CREATE OR REPLACE TABLE `thelook-analysis-ethan.analytics.customer_segments` AS

WITH scored AS (
  SELECT
    *,
    NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,   -- 5 = most recent
    NTILE(5) OVER (ORDER BY monetary)          AS m_score    -- 5 = highest spend
  FROM `thelook-analysis-ethan.analytics.customer_rfm`
)

SELECT
  *,
  CASE
    WHEN frequency >= 3 AND r_score >= 4 THEN 'Champions'
    WHEN frequency >= 2 AND r_score >= 3 THEN 'Loyal'
    WHEN frequency >= 2                  THEN 'Lapsed Repeat'
    WHEN r_score >= 4                    THEN 'New Customers'
    ELSE 'One-Time Lapsed'
  END AS segment
FROM scored;
