-- 1. Composite index for filtering by status and sorting by created_at
CREATE INDEX idx_orders_status_created_at
ON orders (status, created_at DESC);

-- 2. Keyset (cursor) pagination instead of slow OFFSET on large tables
SELECT id, customer_id, total_amount, created_at
FROM orders
WHERE status = 'PAID'
  AND created_at < '2026-01-01T00:00:00Z'
ORDER BY created_at DESC
LIMIT 20;

-- 3. Inspect query plan
EXPLAIN ANALYZE
SELECT id, total_amount
FROM orders
WHERE status = 'PAID'
ORDER BY created_at DESC
LIMIT 20;