-- 03: Users and buyers by traffic source
WITH buyers AS (
  SELECT DISTINCT user_id
  FROM `bigquery-public-data.thelook_ecommerce.orders`
  WHERE created_at < TIMESTAMP('2026-12-01')
)
SELECT
  u.traffic_source,
  COUNT(*)                              AS users,
  COUNT(b.user_id)                      AS buyers,
  ROUND(COUNT(b.user_id) / COUNT(*), 3) AS buyer_rate
FROM `bigquery-public-data.thelook_ecommerce.users` AS u
LEFT JOIN buyers AS b
  ON u.id = b.user_id
WHERE u.created_at < TIMESTAMP('2026-12-01')
GROUP BY u.traffic_source
ORDER BY users DESC;
