-- ============================================================
-- Sales Data Analysis - Query Optimization Techniques
-- Description: Before/after comparisons, indexes, explain plans
-- ============================================================

-- ============================================================
-- OPTIMIZATION 1: Avoid SELECT * — fetch only needed columns
-- ============================================================

-- ❌ BEFORE (inefficient)
-- SELECT * FROM orders o
-- JOIN customers c ON o.customer_id = c.customer_id
-- JOIN order_items oi ON o.order_id = oi.order_id;

-- ✅ AFTER (optimized)
SELECT
    o.order_id,
    o.order_date,
    o.status,
    c.first_name || ' ' || c.last_name AS customer_name,
    SUM(oi.quantity * oi.unit_price)   AS order_total
FROM orders      o
JOIN customers   c  ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status = 'Delivered'
  AND o.order_date >= '2024-01-01'
GROUP BY o.order_id, o.order_date, o.status, c.first_name, c.last_name;


-- ============================================================
-- OPTIMIZATION 2: Use EXISTS instead of IN for large datasets
-- ============================================================

-- ❌ BEFORE (can be slow with large subquery result sets)
-- SELECT customer_id FROM customers
-- WHERE customer_id IN (SELECT customer_id FROM orders WHERE status = 'Delivered');

-- ✅ AFTER (EXISTS short-circuits on first match)
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.status = 'Delivered'
);


-- ============================================================
-- OPTIMIZATION 3: CTE vs Subquery — improve readability & reuse
-- ============================================================

-- ❌ BEFORE (nested subqueries, hard to maintain)
SELECT customer_id, total_spent
FROM (
    SELECT o.customer_id,
           SUM(oi.quantity * oi.unit_price) AS total_spent
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY o.customer_id
) sub
WHERE total_spent > 500;

-- ✅ AFTER (CTE is more readable and can be referenced multiple times)
WITH customer_spending AS (
    SELECT
        o.customer_id,
        SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)) AS total_spent
    FROM orders      o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY o.customer_id
)
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    ROUND(cs.total_spent::NUMERIC, 2)  AS total_spent
FROM customer_spending cs
JOIN customers c ON cs.customer_id = c.customer_id
WHERE cs.total_spent > 500
ORDER BY cs.total_spent DESC;


-- ============================================================
-- OPTIMIZATION 4: Filter early with WHERE before JOIN
-- Push predicates as close to source tables as possible
-- ============================================================

-- ❌ BEFORE (filters applied after full join)
-- SELECT o.order_id, oi.product_id, oi.quantity
-- FROM orders o
-- JOIN order_items oi ON o.order_id = oi.order_id
-- WHERE o.order_date BETWEEN '2024-01-01' AND '2024-12-31'
--   AND o.status = 'Delivered';

-- ✅ AFTER (pre-filter using CTE / derived table)
WITH recent_delivered AS (
    SELECT order_id, order_date, discount_pct
    FROM orders
    WHERE order_date BETWEEN '2024-01-01' AND '2024-12-31'
      AND status = 'Delivered'
)
SELECT
    rd.order_id,
    rd.order_date,
    oi.product_id,
    oi.quantity,
    oi.unit_price,
    ROUND((oi.quantity * oi.unit_price * (1 - rd.discount_pct / 100))::NUMERIC, 2) AS net_amount
FROM recent_delivered rd
JOIN order_items oi ON rd.order_id = oi.order_id;


-- ============================================================
-- OPTIMIZATION 5: Composite Index recommendation
-- Adding a covering index for the most frequent query pattern
-- ============================================================
-- This query is run very frequently:
--   Filter: status, order_date | Output: customer_id, order_id

-- ✅ Recommended index (composite + covering)
CREATE INDEX IF NOT EXISTS idx_orders_status_date_covering
    ON orders (status, order_date)
    INCLUDE (customer_id, region_id, discount_pct);

-- ✅ Partial index for active/pending orders only
CREATE INDEX IF NOT EXISTS idx_orders_pending_shipped
    ON orders (order_date, customer_id)
    WHERE status IN ('Pending', 'Shipped');


-- ============================================================
-- OPTIMIZATION 6: EXPLAIN ANALYZE — inspect query execution plan
-- Run this to detect sequential scans and missing indexes
-- ============================================================
EXPLAIN ANALYZE
SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    r.region_name,
    SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)) AS order_total
FROM orders      o
JOIN customers   c  ON o.customer_id = c.customer_id
JOIN regions     r  ON o.region_id   = r.region_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status = 'Delivered'
  AND o.order_date >= '2024-01-01'
GROUP BY o.order_id, c.first_name, c.last_name, r.region_name
ORDER BY order_total DESC;


-- ============================================================
-- OPTIMIZATION 7: Materialized View for expensive aggregation
-- Pre-compute monthly revenue summary
-- ============================================================
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_monthly_revenue AS
SELECT
    TO_CHAR(o.order_date, 'YYYY-MM')                                    AS month,
    r.region_name,
    c.category_name,
    COUNT(DISTINCT o.order_id)                                           AS total_orders,
    SUM(oi.quantity)                                                     AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100))::NUMERIC, 2) AS net_revenue
FROM orders      o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN regions     r  ON o.region_id   = r.region_id
JOIN products    p  ON oi.product_id = p.product_id
JOIN categories  c  ON p.category_id = c.category_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY
    TO_CHAR(o.order_date, 'YYYY-MM'),
    r.region_name,
    c.category_name
WITH DATA;

-- Index on materialized view for fast lookups
CREATE INDEX IF NOT EXISTS idx_mv_monthly_revenue_month
    ON mv_monthly_revenue (month);

-- Refresh the materialized view (run after new data loads)
-- REFRESH MATERIALIZED VIEW mv_monthly_revenue;
