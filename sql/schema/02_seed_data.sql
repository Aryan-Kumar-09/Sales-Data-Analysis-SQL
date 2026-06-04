-- ============================================================
-- Sales Data Analysis - Sample Data
-- ============================================================

-- Regions
INSERT INTO regions (region_name, country) VALUES
('Northeast', 'USA'), ('Southeast', 'USA'), ('Midwest', 'USA'),
('Southwest', 'USA'), ('West', 'USA');

-- Categories
INSERT INTO categories (category_name, description) VALUES
('Electronics',    'Gadgets, devices, and accessories'),
('Clothing',       'Apparel for men, women, and children'),
('Home & Kitchen', 'Household items and kitchenware'),
('Books',          'Fiction, non-fiction, and educational'),
('Sports',         'Equipment and activewear');

-- Customers (20 sample)
INSERT INTO customers (first_name, last_name, email, city, state, region_id, signup_date, customer_tier) VALUES
('Alice',   'Johnson',  'alice.johnson@email.com',  'New York',     'NY', 1, '2021-03-15', 'Gold'),
('Bob',     'Smith',    'bob.smith@email.com',       'Boston',       'MA', 1, '2021-06-20', 'Silver'),
('Carol',   'Williams', 'carol.w@email.com',         'Atlanta',      'GA', 2, '2021-09-10', 'Platinum'),
('David',   'Brown',    'david.b@email.com',         'Miami',        'FL', 2, '2022-01-05', 'Bronze'),
('Eva',     'Davis',    'eva.davis@email.com',       'Chicago',      'IL', 3, '2022-02-18', 'Gold'),
('Frank',   'Miller',   'frank.m@email.com',         'Detroit',      'MI', 3, '2022-04-22', 'Silver'),
('Grace',   'Wilson',   'grace.w@email.com',         'Houston',      'TX', 4, '2022-07-30', 'Bronze'),
('Henry',   'Moore',    'henry.m@email.com',         'Phoenix',      'AZ', 4, '2022-09-14', 'Gold'),
('Iris',    'Taylor',   'iris.t@email.com',          'Los Angeles',  'CA', 5, '2023-01-11', 'Platinum'),
('Jack',    'Anderson', 'jack.a@email.com',          'San Francisco','CA', 5, '2023-03-05', 'Gold'),
('Karen',   'Thomas',   'karen.t@email.com',         'Seattle',      'WA', 5, '2023-05-19', 'Silver'),
('Leo',     'Jackson',  'leo.j@email.com',           'Portland',     'OR', 5, '2023-07-08', 'Bronze'),
('Mia',     'White',    'mia.w@email.com',           'Charlotte',    'NC', 2, '2023-08-25', 'Silver'),
('Nick',    'Harris',   'nick.h@email.com',          'Columbus',     'OH', 3, '2023-10-02', 'Bronze'),
('Olivia',  'Martin',   'olivia.m@email.com',        'Denver',       'CO', 4, '2024-01-15', 'Gold'),
('Paul',    'Garcia',   'paul.g@email.com',          'Austin',       'TX', 4, '2024-02-28', 'Silver'),
('Quinn',   'Martinez', 'quinn.m@email.com',         'Las Vegas',    'NV', 5, '2024-04-10', 'Bronze'),
('Rachel',  'Robinson', 'rachel.r@email.com',        'Philadelphia', 'PA', 1, '2024-06-01', 'Gold'),
('Sam',     'Clark',    'sam.c@email.com',           'Nashville',    'TN', 2, '2024-07-20', 'Silver'),
('Tina',    'Lewis',    'tina.l@email.com',          'Minneapolis',  'MN', 3, '2024-09-05', 'Platinum');

-- Products (25 sample)
INSERT INTO products (product_name, category_id, unit_price, cost_price, stock_qty) VALUES
('Laptop Pro 15"',          1, 1299.99,  780.00, 50),
('Wireless Headphones',     1,  199.99,   85.00, 200),
('Smartphone X12',          1,  899.99,  520.00, 75),
('USB-C Hub 7-in-1',        1,   49.99,   18.00, 300),
('Smartwatch Series 5',     1,  349.99,  160.00, 120),
('Men\'s Running Shoes',    2,   89.99,   35.00, 180),
('Women\'s Yoga Pants',     2,   59.99,   20.00, 250),
('Classic Denim Jacket',    2,  119.99,   48.00, 100),
('Kids T-Shirt Pack (5)',   2,   34.99,   12.00, 400),
('Winter Puffer Coat',      2,  179.99,   70.00,  60),
('Non-Stick Cookware Set',  3,  149.99,   60.00,  80),
('Air Fryer XL',            3,   99.99,   42.00, 110),
('Bamboo Cutting Board',    3,   29.99,   10.00, 350),
('Coffee Maker Deluxe',     3,   79.99,   32.00, 140),
('Stainless Steel Blender', 3,   69.99,   28.00,  90),
('Python for Data Science', 4,   44.99,   12.00, 500),
('The Art of SQL',          4,   39.99,   10.00, 300),
('Clean Code',              4,   49.99,   14.00, 280),
('Business Analytics',      4,   54.99,   16.00, 200),
('Machine Learning Basics', 4,   59.99,   18.00, 170),
('Yoga Mat Premium',        5,   39.99,   14.00, 300),
('Resistance Bands Set',    5,   24.99,    8.00, 450),
('Dumbbell Set 20kg',       5,   89.99,   38.00,  70),
('Cycling Helmet',          5,   69.99,   28.00, 130),
('Tennis Racket Pro',       5,  129.99,   52.00,  85);

-- Orders (30 sample across different dates/statuses)
INSERT INTO orders (customer_id, order_date, ship_date, status, discount_pct, region_id) VALUES
( 1, '2023-01-10', '2023-01-12', 'Delivered',  5.00, 1),
( 3, '2023-02-14', '2023-02-15', 'Delivered', 10.00, 2),
( 5, '2023-03-20', '2023-03-22', 'Delivered',  0.00, 3),
( 7, '2023-04-05', '2023-04-07', 'Delivered', 15.00, 4),
( 9, '2023-05-18', '2023-05-20', 'Delivered',  0.00, 5),
( 2, '2023-06-22', '2023-06-24', 'Delivered',  5.00, 1),
( 4, '2023-07-30', '2023-08-01', 'Delivered',  0.00, 2),
( 6, '2023-08-15', '2023-08-17', 'Delivered', 20.00, 3),
( 8, '2023-09-09', '2023-09-11', 'Delivered', 10.00, 4),
(10, '2023-10-25', '2023-10-27', 'Delivered',  0.00, 5),
(11, '2023-11-11', '2023-11-13', 'Delivered',  5.00, 5),
(12, '2023-12-05', '2023-12-07', 'Delivered', 10.00, 5),
( 1, '2024-01-08', '2024-01-10', 'Delivered',  0.00, 1),
( 3, '2024-02-14', '2024-02-16', 'Delivered', 15.00, 2),
( 5, '2024-03-22', '2024-03-24', 'Delivered',  5.00, 3),
(13, '2024-04-10', NULL,         'Cancelled',  0.00, 2),
(14, '2024-05-05', '2024-05-07', 'Delivered',  0.00, 3),
(15, '2024-06-18', '2024-06-20', 'Delivered', 10.00, 4),
(16, '2024-07-25', '2024-07-27', 'Shipped',    5.00, 4),
(17, '2024-08-12', NULL,         'Pending',    0.00, 5),
( 9, '2024-09-03', '2024-09-05', 'Delivered',  0.00, 5),
(10, '2024-10-15', '2024-10-17', 'Delivered', 20.00, 5),
(18, '2024-11-20', '2024-11-22', 'Delivered',  5.00, 1),
(19, '2024-12-01', '2024-12-03', 'Delivered', 10.00, 2),
(20, '2025-01-07', '2025-01-09', 'Delivered',  0.00, 3),
( 2, '2025-02-14', '2025-02-16', 'Delivered', 15.00, 1),
( 6, '2025-03-10', '2025-03-12', 'Returned',   0.00, 3),
( 8, '2025-04-05', NULL,         'Pending',    5.00, 4),
( 4, '2025-05-20', '2025-05-22', 'Delivered',  0.00, 2),
(12, '2025-06-02', NULL,         'Shipped',   10.00, 5);

-- Order Items
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
-- Order 1
(1, 1, 1, 1299.99), (1, 4, 2, 49.99),
-- Order 2
(2, 3, 1, 899.99), (2, 2, 1, 199.99),
-- Order 3
(3, 5, 1, 349.99), (3, 21, 2, 39.99),
-- Order 4
(4, 6, 1, 89.99),  (4, 22, 3, 24.99),
-- Order 5
(5, 11, 1, 149.99),(5, 13, 2, 29.99),
-- Order 6
(6, 16, 2, 44.99), (6, 17, 1, 39.99),
-- Order 7
(7, 8, 1, 119.99), (7, 10, 1, 179.99),
-- Order 8
(8, 12, 1, 99.99), (8, 14, 1, 79.99),
-- Order 9
(9, 23, 1, 89.99), (9, 24, 1, 69.99),
-- Order 10
(10, 18, 1, 54.99),(10, 20, 2, 59.99),
-- Order 11
(11, 2, 1, 199.99),(11, 4, 1, 49.99),
-- Order 12
(12, 7, 2, 59.99), (12, 9, 1, 34.99),
-- Order 13
(13, 1, 1, 1299.99),
-- Order 14
(14, 3, 1, 899.99),(14, 5, 1, 349.99),
-- Order 15
(15, 11,1, 149.99),(15, 15, 1, 69.99),
-- Order 16 (cancelled)
(16, 6, 2, 89.99),
-- Order 17
(17, 25,1, 129.99),(17, 21, 1, 39.99),
-- Order 18
(18, 12,1, 99.99), (18, 13, 3, 29.99),
-- Order 19
(19, 4, 2, 49.99), (19, 16, 1, 44.99),
-- Order 20 (pending)
(20, 2, 1, 199.99),
-- Order 21
(21, 19,1, 54.99), (21, 20, 1, 59.99),
-- Order 22
(22, 1, 1, 1299.99),(22, 2, 1, 199.99),
-- Order 23
(23, 8, 1, 119.99),(23, 7, 2, 59.99),
-- Order 24
(24, 14,1, 79.99), (24, 15, 1, 69.99),
-- Order 25
(25, 23,1, 89.99), (25, 22, 2, 24.99),
-- Order 26
(26, 17,2, 39.99), (26, 18, 1, 54.99),
-- Order 27 (returned)
(27, 5, 1, 349.99),
-- Order 28 (pending)
(28, 24,1, 69.99), (28, 25, 1, 129.99),
-- Order 29
(29, 10,1, 179.99),(29, 6, 1, 89.99),
-- Order 30
(30, 3, 1, 899.99);
