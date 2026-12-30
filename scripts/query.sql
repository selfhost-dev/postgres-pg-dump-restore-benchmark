EXPLAIN (ANALYZE, BUFFERS)
SELECT c.name, count(*)
FROM orders_1 o JOIN customers c ON c.id = o.customer_id
WHERE o.created_at < timestamptz '2025-01-01 00:10+00'
GROUP BY c.name;
