# 📊 Sales Data Analysis Using SQL

A portfolio project demonstrating advanced SQL skills through real-world sales data analysis — including complex joins, aggregations, subqueries, window functions, and query optimization.

---

## 🗂️ Project Structure

```
sales-data-analysis-sql/
│
├── sql/
│   ├── schema/
│   │   ├── 01_create_tables.sql      # Database schema (DDL)
│   │   └── 02_seed_data.sql          # Sample data (30 orders, 20 customers, 25 products)
│   │
│   ├── queries/
│   │   ├── 01_sales_trends.sql       # Revenue trends, MoM growth, quarterly analysis
│   │   ├── 02_customer_behavior.sql  # RFM, CLV, cohort, repeat-customer analysis
│   │   └── 03_advanced_analytics.sql # Window functions, ROLLUP, correlated subqueries
│   │
│   └── optimization/
│       └── query_optimization.sql    # Indexes, CTEs, EXPLAIN ANALYZE, materialized views
│
├── reports/
│   ├── generate_report.py            # Python script → HTML sales report + charts
│   └── output/                       # Auto-generated report files (gitignored)
│
├── data/                             # (Optional) CSV exports of query results
├── docs/
│   └── er_diagram.md                 # Entity-Relationship diagram (text)
│
└── README.md
```

---

## 🧱 Database Schema

Five core tables model a realistic e-commerce sales system:

| Table | Description |
|---|---|
| `regions` | Geographic sales regions |
| `categories` | Product categories |
| `customers` | Customer profiles with tier segmentation |
| `products` | Product catalog with pricing and cost |
| `orders` | Order headers with status and discount |
| `order_items` | Line items linking orders to products |

**ER Diagram (simplified):**
```
customers ──< orders ──< order_items >── products >── categories
    │                         │
 regions              regions (shipping)
```

---

## 📝 SQL Concepts Covered

### 1. Sales Trend Analysis (`01_sales_trends.sql`)

| Query | Concepts Used |
|---|---|
| Monthly Revenue + MoM Growth | `LAG()` window function, date formatting |
| Quarterly Revenue + YTD Running Total | `SUM() OVER PARTITION BY` |
| Top Products per Category | `RANK() OVER PARTITION BY` |
| Regional Revenue Share | Scalar subquery, percentage calculation |
| Average Order Value by Quarter | Aggregation with `GROUP BY` |

### 2. Customer Behavior (`02_customer_behavior.sql`)

| Query | Concepts Used |
|---|---|
| RFM Segmentation | `NTILE()`, multi-level `CASE WHEN`, CTEs |
| Customer Lifetime Value (CLV) | Multi-table joins, date arithmetic |
| Cohort Retention Analysis | Self-join, CTE chaining, retention % |
| Repeat vs One-Time Customers | Bucketed aggregation, `SUM() OVER()` |
| Revenue by Customer Tier | GROUP BY with aggregated metrics |

### 3. Advanced Analytics (`03_advanced_analytics.sql`)

| Query | Concepts Used |
|---|---|
| Product Profitability + Ranking | `DENSE_RANK()`, `PERCENT_RANK()` |
| Order Fulfilment Speed | Date subtraction, CASE classification |
| Cross-Category Purchase Patterns | `STRING_AGG()`, multi-CTE pipeline |
| 7-Day Moving Average | `AVG() OVER (ROWS BETWEEN ...)` |
| Revenue by Region + Category | `ROLLUP`, `COALESCE` for subtotals |
| Above-Average Spenders | Correlated subquery with `HAVING` |

### 4. Query Optimization (`query_optimization.sql`)

- ✅ Replacing `SELECT *` with targeted columns
- ✅ `EXISTS` vs `IN` for large subqueries
- ✅ CTEs for readability and reuse
- ✅ Early filtering to reduce join size
- ✅ Composite and partial indexes
- ✅ `EXPLAIN ANALYZE` for query plans
- ✅ Materialized views for expensive aggregations

---

## ⚙️ Setup & Usage

### Prerequisites
- PostgreSQL 13+ (or adapt for MySQL / SQLite)
- Python 3.8+ (for report generation only)

### 1. Create the Database

```bash
psql -U postgres -c "CREATE DATABASE sales_analysis;"
psql -U postgres -d sales_analysis -f sql/schema/01_create_tables.sql
psql -U postgres -d sales_analysis -f sql/schema/02_seed_data.sql
```

### 2. Run the Queries

```bash
# Sales trends
psql -U postgres -d sales_analysis -f sql/queries/01_sales_trends.sql

# Customer behavior
psql -U postgres -d sales_analysis -f sql/queries/02_customer_behavior.sql

# Advanced analytics
psql -U postgres -d sales_analysis -f sql/queries/03_advanced_analytics.sql

# Optimization examples
psql -U postgres -d sales_analysis -f sql/optimization/query_optimization.sql
```

### 3. Generate HTML Report (Optional)

```bash
pip install pandas matplotlib
python reports/generate_report.py
# Opens: reports/output/sales_report.html
```

---

## 📊 Key Insights from Sample Data

| Metric | Value |
|---|---|
| Total Revenue (all periods) | ~$19,030 |
| Total Orders | 28 (delivered) |
| Highest-revenue region | West |
| Best-selling category | Electronics |
| Top product by revenue | Laptop Pro 15" |
| Average Order Value | ~$679 |

---

## 🔍 Sample Query — RFM Segmentation (Preview)

```sql
WITH rfm_scores AS (
    SELECT customer_id,
           NTILE(5) OVER (ORDER BY MAX(order_date) DESC)         AS recency_score,
           NTILE(5) OVER (ORDER BY COUNT(DISTINCT order_id) ASC) AS frequency_score,
           NTILE(5) OVER (ORDER BY SUM(revenue) ASC)             AS monetary_score
    FROM ...
)
SELECT *,
    CASE
        WHEN recency_score + frequency_score + monetary_score >= 13 THEN 'Champion'
        WHEN recency_score + frequency_score + monetary_score >= 10 THEN 'Loyal Customer'
        ...
    END AS rfm_segment
FROM rfm_scores;
```

---

## 🛠️ Tech Stack

- **Database:** PostgreSQL 15
- **Language:** SQL (ANSI + PostgreSQL extensions)
- **Reporting:** Python 3, pandas, matplotlib
- **Version Control:** Git / GitHub

---

## 📁 Files to Gitignore

```
reports/output/
*.pyc
__pycache__/
.env
```

---

## 📄 License

This project is open-source and available under the [MIT License](LICENSE).

---

## 👤 Author

**Your Name**
- GitHub: [https://github.com/Aryan-Kumar-09]
- LinkedIn: [https://www.linkedin.com/in/aryankumar09/]

> ⭐ If you found this project useful, give it a star on GitHub!
