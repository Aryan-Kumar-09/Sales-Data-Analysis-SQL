-- ============================================================
-- Sales Data Analysis - Customer Behavior Queries
-- Description: RFM analysis, CLV, cohort, repeat customers
-- ============================================================

-- ============================================================
-- Query 1: RFM Analysis (Recency, Frequency, Monetary)
-- Subquery + window functions for customer segmentation
-- ============================================================
WITH rfm_base AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name          AS customer_name,
        c.customer_tier,
        MAX(o.order_date)                            AS last_order_date,
        COUNT(DISTINCT o.order_id)                   AS order_frequency,
        SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)) AS total_spent
    FROM customers c
    JOIN orders     o  ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id   = oi.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY c.customer_id, c.first_name, c.last_name, c.customer_tier
),
rfm_scores AS (
    SELECT *,
        CURRENT_DATE - last_order_date                      AS days_since_last_order,
        NTILE(5) OVER (ORDER BY last_order_date DESC)       AS recency_score,
        NTILE(5) OVER (ORDER BY order_frequency  ASC)       AS frequency_score,
        NTILE(5) OVER (ORDER BY total_spent       ASC)      AS monetary_score
    FROM rfm_base
)
SELECT
    customer_id,
    customer_name,
    customer_tier,
    days_since_last_order,
    order_frequency,
    ROUND(total_spent::NUMERIC, 2)  AS total_spent,
    recency_score,
    frequency_score,
    monetary_score,
    (recency_score + frequency_score + monetary_score)  AS rfm_total,
    CASE
        WHEN (recency_score + frequency_score + monetary_score) >= 13 THEN 'Champion'
        WHEN (recency_score + frequency_score + monetary_score) >= 10 THEN 'Loyal Customer'
        WHEN recency_score >= 4 AND frequency_score <= 2              THEN 'Promising'
        WHEN recency_score <= 2 AND monetary_score >= 4               THEN 'At Risk'
        WHEN (recency_score + frequency_score + monetary_score) <= 5  THEN 'Lost'
        ELSE 'Needs Attention'
    END                                                  AS rfm_segment
FROM rfm_scores
ORDER BY rfm_total DESC;


-- ============================================================
-- Query 2: Customer Lifetime Value (CLV)
-- Multiple joins + CTE
-- ============================================================
WITH customer_orders AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name     AS customer_name,
        c.signup_date,
        c.customer_tier,
        COUNT(DISTINCT o.order_id)             AS total_orders,
        SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100)) AS total_revenue,
        MIN(o.order_date)                       AS first_order,
        MAX(o.order_date)                       AS last_order,
        (MAX(o.order_date) - MIN(o.order_date)) AS customer_lifespan_days
    FROM customers   c
    JOIN orders      o  ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id    = oi.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY c.customer_id, c.first_name, c.last_name, c.signup_date, c.customer_tier
)
SELECT
    customer_id,
    customer_name,
    customer_tier,
    total_orders,
    ROUND(total_revenue::NUMERIC, 2)        AS total_revenue,
    ROUND((total_revenue / total_orders)::NUMERIC, 2) AS avg_order_value,
    customer_lifespan_days,
    -- Annualised CLV estimate
    ROUND(
        CASE
            WHEN customer_lifespan_days > 0
            THEN (total_revenue / customer_lifespan_days) * 365
            ELSE total_revenue
        END::NUMERIC, 2
    )                                       AS estimated_annual_clv
FROM customer_orders
ORDER BY estimated_annual_clv DESC;


-- ============================================================
-- Query 3: Cohort Analysis – Retention by Signup Month
-- CTE + self-join + window functions
-- ============================================================
WITH cohort_base AS (
    SELECT
        c.customer_id,
        TO_CHAR(c.signup_date, 'YYYY-MM')        AS cohort_month,
        TO_CHAR(o.order_date,  'YYYY-MM')        AS order_month
    FROM customers   c
    JOIN orders      o ON c.customer_id = o.customer_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
),
cohort_size AS (
    SELECT cohort_month, COUNT(DISTINCT customer_id) AS cohort_customers
    FROM cohort_base
    GROUP BY cohort_month
),
cohort_activity AS (
    SELECT
        cb.cohort_month,
        cb.order_month,
        COUNT(DISTINCT cb.customer_id) AS active_customers
    FROM cohort_base cb
    GROUP BY cb.cohort_month, cb.order_month
)
SELECT
    ca.cohort_month,
    ca.order_month,
    cs.cohort_customers,
    ca.active_customers,
    ROUND(ca.active_customers * 100.0 / cs.cohort_customers, 1) AS retention_pct
FROM cohort_activity ca
JOIN cohort_size     cs ON ca.cohort_month = cs.cohort_month
ORDER BY ca.cohort_month, ca.order_month;


-- ============================================================
-- Query 4: Repeat vs One-Time Customers
-- CASE + aggregation
-- ============================================================
WITH customer_order_count AS (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS num_orders
    FROM orders
    WHERE status NOT IN ('Cancelled', 'Returned')
    GROUP BY customer_id
)
SELECT
    CASE
        WHEN num_orders = 1 THEN 'One-Time'
        WHEN num_orders BETWEEN 2 AND 3 THEN 'Occasional (2-3)'
        WHEN num_orders BETWEEN 4 AND 6 THEN 'Regular (4-6)'
        ELSE 'Loyal (7+)'
    END                                           AS customer_type,
    COUNT(*)                                       AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct_of_total
FROM customer_order_count
GROUP BY
    CASE
        WHEN num_orders = 1 THEN 'One-Time'
        WHEN num_orders BETWEEN 2 AND 3 THEN 'Occasional (2-3)'
        WHEN num_orders BETWEEN 4 AND 6 THEN 'Regular (4-6)'
        ELSE 'Loyal (7+)'
    END
ORDER BY customer_count DESC;


-- ============================================================
-- Query 5: Customer Tier Revenue Breakdown
-- ============================================================
SELECT
    c.customer_tier,
    COUNT(DISTINCT c.customer_id)                                        AS customers,
    COUNT(DISTINCT o.order_id)                                           AS total_orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100))::NUMERIC, 2) AS total_revenue,
    ROUND(AVG(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100))::NUMERIC, 2) AS avg_item_value,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - o.discount_pct / 100))
        / COUNT(DISTINCT o.order_id)::NUMERIC, 2
    )                                                                    AS avg_order_value
FROM customers   c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.customer_tier
ORDER BY total_revenue DESC;
