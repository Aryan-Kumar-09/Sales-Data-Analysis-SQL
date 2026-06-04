-- ============================================================
-- Sales Data Analysis - Database Schema
-- Author: Sales Analytics Team
-- Description: Core tables for sales data analysis project
-- ============================================================

-- Drop tables if they exist (for fresh setup)
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS regions;

-- ============================================================
-- Table: regions
-- ============================================================
CREATE TABLE regions (
    region_id   SERIAL PRIMARY KEY,
    region_name VARCHAR(50) NOT NULL,
    country     VARCHAR(50) NOT NULL DEFAULT 'USA'
);

-- ============================================================
-- Table: categories
-- ============================================================
CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description   TEXT
);

-- ============================================================
-- Table: customers
-- ============================================================
CREATE TABLE customers (
    customer_id   SERIAL PRIMARY KEY,
    first_name    VARCHAR(50)  NOT NULL,
    last_name     VARCHAR(50)  NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    phone         VARCHAR(20),
    city          VARCHAR(50),
    state         VARCHAR(50),
    region_id     INT REFERENCES regions(region_id),
    signup_date   DATE         NOT NULL DEFAULT CURRENT_DATE,
    customer_tier VARCHAR(20)  CHECK (customer_tier IN ('Bronze','Silver','Gold','Platinum')) DEFAULT 'Bronze'
);

-- ============================================================
-- Table: products
-- ============================================================
CREATE TABLE products (
    product_id    SERIAL PRIMARY KEY,
    product_name  VARCHAR(150) NOT NULL,
    category_id   INT REFERENCES categories(category_id),
    unit_price    NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
    cost_price    NUMERIC(10,2) NOT NULL CHECK (cost_price > 0),
    stock_qty     INT          NOT NULL DEFAULT 0,
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE
);

-- ============================================================
-- Table: orders
-- ============================================================
CREATE TABLE orders (
    order_id     SERIAL PRIMARY KEY,
    customer_id  INT REFERENCES customers(customer_id),
    order_date   DATE         NOT NULL DEFAULT CURRENT_DATE,
    ship_date    DATE,
    status       VARCHAR(20)  CHECK (status IN ('Pending','Shipped','Delivered','Cancelled','Returned')) DEFAULT 'Pending',
    discount_pct NUMERIC(5,2) DEFAULT 0 CHECK (discount_pct BETWEEN 0 AND 100),
    region_id    INT REFERENCES regions(region_id)
);

-- ============================================================
-- Table: order_items
-- ============================================================
CREATE TABLE order_items (
    item_id     SERIAL PRIMARY KEY,
    order_id    INT REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id  INT REFERENCES products(product_id),
    quantity    INT           NOT NULL CHECK (quantity > 0),
    unit_price  NUMERIC(10,2) NOT NULL CHECK (unit_price > 0)
);

-- ============================================================
-- Indexes for query performance
-- ============================================================
CREATE INDEX idx_orders_customer    ON orders(customer_id);
CREATE INDEX idx_orders_date        ON orders(order_date);
CREATE INDEX idx_orders_status      ON orders(status);
CREATE INDEX idx_order_items_order  ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_products_category  ON products(category_id);
CREATE INDEX idx_customers_region   ON customers(region_id);
CREATE INDEX idx_customers_tier     ON customers(customer_tier);
