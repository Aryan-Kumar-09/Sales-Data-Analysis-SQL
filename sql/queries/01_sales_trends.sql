-- ============================================================
-- Sales Data Analysis - Sales Trend Queries
-- Description: Monthly, quarterly, yearly revenue analysis
-- ============================================================

-- ============================================================
-- Query 1: Monthly Revenue Trend (with MoM Growth %)
-- Window Function: LAG to compute month-over-month change
-- ============================================================
SELECT
    TO_CHAR(o.order_date, 'YYYY-MM')                                   AS month,
    COUNT(DISTINCT o.order_id)                                          AS total_orders,
    COUNT(DISTINCT o.customer_id)                                       AS unique_customers,
    SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100))      AS net_revenue,
    LAG(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)))
        OVER (ORDER BY TO_CHAR(o.order_date, 'YYYY-MM'))                AS prev_month_revenue,
    ROUND(
        (SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100))
         - LAG(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)))
               OVER (ORDER BY TO_CHAR(o.order_date, 'YYYY-MM')))
        / NULLIF(LAG(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)))
               OVER (ORDER BY TO_CHAR(o.order_date, 'YYYY-MM')), 0) * 100, 2
    )                                                                   AS mom_growth_pct
FROM orders  o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY TO_CHAR(o.order_date, 'YYYY-MM')
ORDER BY month;


-- ============================================================
-- Query 2: Quarterly Sales Summary with Running Total
-- Window Function: SUM OVER (running total by year-quarter)
-- ============================================================
SELECT
    EXTRACT(YEAR  FROM o.order_date)                            AS year,
    EXTRACT(QUARTER FROM o.order_date)                          AS quarter,
    SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)) AS quarterly_revenue,
    SUM(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)))
        OVER (PARTITION BY EXTRACT(YEAR FROM o.order_date)
              ORDER BY EXTRACT(QUARTER FROM o.order_date))      AS ytd_revenue,
    COUNT(DISTINCT o.order_id)                                  AS orders_count
FROM orders  o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY
    EXTRACT(YEAR  FROM o.order_date),
    EXTRACT(QUARTER FROM o.order_date)
ORDER BY year, quarter;


-- ============================================================
-- Query 3: Top 5 Best-Selling Products per Category
-- Window Function: RANK() OVER PARTITION BY category
-- ============================================================
WITH product_sales AS (
    SELECT
        c.category_name,
        p.product_name,
        SUM(oi.quantity)                                           AS units_sold,
        SUM(oi.quantity * oi.unit_price)                          AS gross_revenue,
        SUM(oi.quantity * (oi.unit_price - p.cost_price))         AS gross_profit,
        RANK() OVER (
            PARTITION BY c.category_id
            ORDER BY SUM(oi.quantity) DESC
        )                                                          AS rank_in_category
    FROM order_items oi
    JOIN products  p  ON oi.product_id  = p.product_id
    JOIN categories c ON p.category_id  = c.category_id
    JOIN orders    o  ON oi.order_id    = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY c.category_id, c.category_name, p.product_id, p.product_name, p.cost_price
)
SELECT *
FROM product_sales
WHERE rank_in_category <= 5
ORDER BY category_name, rank_in_category;


-- ============================================================
-- Query 4: Regional Sales Comparison with Contribution %
-- Aggregation + subquery for total revenue share
-- ============================================================
SELECT
    r.region_name,
    COUNT(DISTINCT o.order_id)                                              AS total_orders,
    COUNT(DISTINCT o.customer_id)                                           AS unique_customers,
    SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100))          AS regional_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100))
        / (SELECT SUM(oi2.quantity * oi2.unit_price * (1 - o2.discount_pct / 100))
           FROM order_items oi2
           JOIN orders o2 ON oi2.order_id = o2.order_id
           WHERE o2.status NOT IN ('Cancelled','Returned')) * 100, 2
    )                                                                        AS revenue_share_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN regions r      ON o.region_id = r.region_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY r.region_id, r.region_name
ORDER BY regional_revenue DESC;


-- ============================================================
-- Query 5: Average Order Value (AOV) Trend by Quarter
-- ============================================================
SELECT
    EXTRACT(YEAR    FROM o.order_date)  AS year,
    EXTRACT(QUARTER FROM o.order_date)  AS quarter,
    COUNT(DISTINCT o.order_id)          AS orders,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100))
        / COUNT(DISTINCT o.order_id), 2
    )                                   AS avg_order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY
    EXTRACT(YEAR    FROM o.order_date),
    EXTRACT(QUARTER FROM o.order_date)
ORDER BY year, quarter;
