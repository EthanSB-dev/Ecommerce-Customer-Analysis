-- 02: Data quality checks on order_items
SELECT
  COUNT(*)                                        AS total_items,
  COUNT(DISTINCT oi.id)                           AS distinct_item_ids,  -- should equal total_items
  COUNTIF(oi.user_id IS NULL)                     AS null_user_id,
  COUNTIF(oi.product_id IS NULL)                  AS null_product_id,
  COUNTIF(oi.sale_price IS NULL OR oi.sale_price <= 0) AS bad_price,
  COUNTIF(o.order_id IS NULL)                     AS orphan_items        -- items with no matching order
FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
LEFT JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
  ON oi.order_id = o.order_id
WHERE oi.created_at < TIMESTAMP('2026-12-01');
