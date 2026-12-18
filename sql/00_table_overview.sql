-- 00_table_overview, with the Dec 1, 2026 cutoff applied
SELECT 'orders' AS table_name, COUNT(*) AS row_count,
       MIN(created_at) AS first_date, MAX(created_at) AS last_date
FROM `bigquery-public-data.thelook_ecommerce.orders`
WHERE created_at < TIMESTAMP('2026-12-01')      -- cutoff
UNION ALL
SELECT 'order_items', COUNT(*), MIN(created_at), MAX(created_at)
FROM `bigquery-public-data.thelook_ecommerce.order_items`
WHERE created_at < TIMESTAMP('2026-12-01')      -- cutoff
UNION ALL
SELECT 'users', COUNT(*), MIN(created_at), MAX(created_at)
FROM `bigquery-public-data.thelook_ecommerce.users`
WHERE created_at < TIMESTAMP('2026-12-01')      -- cutoff
UNION ALL
SELECT 'events', COUNT(*), MIN(created_at), MAX(created_at)
FROM `bigquery-public-data.thelook_ecommerce.events`
WHERE created_at < TIMESTAMP('2026-12-01');     -- cutoff
