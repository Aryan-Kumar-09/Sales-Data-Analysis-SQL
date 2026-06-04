-- ============================================================
-- Sales Data Analysis - Advanced Queries
-- Description: Complex joins, window functions, subqueries
-- ============================================================

-- ============================================================
-- Query 1: Product Profitability with Margin & Rank
-- Window Function: DENSE_RANK + PERCENT_RANK
-- ============================================================
WITH product_metrics AS (
    SELECT
        p.product_id,
        p.product_name,
        c.category_name,
        SUM(oi.quantity)                                     AS units_sold,
        SUM(oi.quantity * oi.unit_price)                     AS gross_revenue,
        SUM(oi.quantity * p.cost_price)                      AS total_cost,
        SUM(oi.quantity * (oi.unit_price - p.cost_price))    AS gross_profit
    FROM order_items oi
    JOIN products   p  ON oi.product_id = p.product_id
    JOIN categories c  ON p.category_id = c.category_id
    JOIN orders     o  ON oi.order_id   = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY p.product_id, p.product_name, c.category_name
)
SELECT
    product_name,
    category_name,
    units_sold,
    ROUND(gross_revenue::NUMERIC, 2)    AS gross_revenue,
    ROUND(gross_profit::NUMERIC, 2)     AS gross_profit,
    ROUND((gross_profit / NULLIF(gross_revenue, 0) * 100)::NUMERIC, 2) AS profit_margin_pct,
    DENSE_RANK()  OVER (ORDER BY gross_profit   DESC)       AS profit_rank,
    DENSE_RANK()  OVER (ORDER BY units_sold     DESC)       AS sales_volume_rank,
    ROUND(PERCENT_RANK() OVER (ORDER BY gross_profit ASC) * 100, 1) AS profit_percentile
FROM product_metrics
ORDER BY gross_profit DESC;


-- ============================================================
-- Query 2: Order Fulfilment Metrics
-- Days to ship, late-shipment analysis
-- ============================================================
SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name   AS customer_name,
    o.order_date,
    o.ship_date,
    o.status,
    (o.ship_date - o.order_date)          AS days_to_ship,
    CASE
        WHEN (o.ship_date - o.order_date) <= 2 THEN 'Fast (≤2 days)'
        WHEN (o.ship_date - o.order_date) <= 5 THEN 'Standard (3-5 days)'
        ELSE 'Slow (>5 days)'
    END                                   AS shipment_speed,
    SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)) AS order_value
FROM orders      o
JOIN customers   c  ON o.customer_id  = c.customer_id
JOIN order_items oi ON o.order_id     = oi.order_id
WHERE o.ship_date IS NOT NULL
  AND o.status NOT IN ('Cancelled', 'Returned')
GROUP BY o.order_id, c.first_name, c.last_name, o.order_date, o.ship_date, o.status, o.discount_pct
ORDER BY days_to_ship DESC;


-- ============================================================
-- Query 3: Cross-Category Purchase Patterns
-- Customers who bought from multiple categories (complex join)
-- ============================================================
WITH customer_categories AS (
    SELECT
        o.customer_id,
        c.category_name,
        COUNT(DISTINCT oi.item_id) AS items_bought
    FROM orders      o
    JOIN order_items oi ON o.order_id   = oi.order_id
    JOIN products    p  ON oi.product_id = p.product_id
    JOIN categories  c  ON p.category_id = c.category_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY o.customer_id, c.category_name
),
customer_category_count AS (
    SELECT
        customer_id,
        COUNT(DISTINCT category_name) AS categories_purchased,
        STRING_AGG(category_name, ', ' ORDER BY category_name) AS categories_list
    FROM customer_categories
    GROUP BY customer_id
)
SELECT
    cu.first_name || ' ' || cu.last_name AS customer_name,
    cu.customer_tier,
    ccc.categories_purchased,
    ccc.categories_list
FROM customer_category_count ccc
JOIN customers cu ON ccc.customer_id = cu.customer_id
ORDER BY categories_purchased DESC, customer_name;


-- ============================================================
-- Query 4: Moving Average of Revenue (7-day window)
-- Window Function: AVG OVER ROWS BETWEEN
-- ============================================================
WITH daily_revenue AS (
    SELECT
        o.order_date,
        SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)) AS daily_revenue
    FROM orders      o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY o.order_date
)
SELECT
    order_date,
    ROUND(daily_revenue::NUMERIC, 2)        AS daily_revenue,
    ROUND(AVG(daily_revenue) OVER (
        ORDER BY order_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    )::NUMERIC, 2)                           AS moving_avg_7day,
    ROUND(SUM(daily_revenue) OVER (
        ORDER BY order_date
    )::NUMERIC, 2)                           AS cumulative_revenue
FROM daily_revenue
ORDER BY order_date;


-- ============================================================
-- Query 5: Revenue Contribution using ROLLUP
-- Grouped subtotals: Region → Category → Total
-- ============================================================
SELECT
    COALESCE(r.region_name, 'ALL REGIONS')    AS region,
    COALESCE(c.category_name, 'ALL CATEGORIES') AS category,
    COUNT(DISTINCT o.order_id)                 AS orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100))::NUMERIC, 2) AS revenue
FROM orders      o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN regions     r  ON o.region_id   = r.region_id
JOIN products    p  ON oi.product_id = p.product_id
JOIN categories  c  ON p.category_id = c.category_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY ROLLUP(r.region_name, c.category_name)
ORDER BY region NULLS LAST, category NULLS LAST;


-- ============================================================
-- Query 6: Find Customers with Above-Average Spending
-- Correlated subquery
-- ============================================================
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name  AS customer_name,
    c.customer_tier,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100))::NUMERIC, 2) AS total_spent
FROM customers   c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.customer_id, c.first_name, c.last_name, c.customer_tier
HAVING SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)) >
    (
        SELECT AVG(customer_total)
        FROM (
            SELECT SUM(oi2.quantity * oi2.unit_price * (1 - o2.discount_pct / 100)) AS customer_total
            FROM orders      o2
            JOIN order_items oi2 ON o2.order_id = oi2.order_id
            WHERE o2.status NOT IN ('Cancelled', 'Returned')
            GROUP BY o2.customer_id
        ) sub
    )
ORDER BY total_spent DESC;
