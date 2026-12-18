-- 01: How are order items split by status?
SELECT
  status,
  COUNT(*) AS items,
  ROUND(COUNT(*) / SUM(COUNT(*)) OVER (), 3) AS share_of_items,
  ROUND(SUM(sale_price), 3) AS revenue
FROM `bigquery-public-data.thelook_ecommerce.order_items`
WHERE created_at < TIMESTAMP('2026-12-01')
GROUP BY status
ORDER BY items DESC;
