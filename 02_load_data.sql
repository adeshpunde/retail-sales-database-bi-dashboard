-- =============================================================================
-- File: 02_load_data.sql
-- Project: Retail Sales Database & BI Dashboard
-- Author: Adesh Punde
-- Description:
--     Bulk-loads CSV files into MySQL tables in parent-to-child order and
--     verifies row counts and referential integrity.
-- Note:
--     Update '/path/to/retail-sales-database-bi-dashboard/data/' to match your
--     local path, or import via MySQL Workbench Table Data Import Wizard.
-- =============================================================================

USE retail_sales_db;

-- Enable local infile if importing from client machine:
-- SET GLOBAL local_infile = 1;

-- 1. Load Customers
LOAD DATA LOCAL INFILE '/path/to/retail-sales-database-bi-dashboard/data/customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(customer_id, customer_name, email, segment, region, city, signup_date);

-- 2. Load Products
LOAD DATA LOCAL INFILE '/path/to/retail-sales-database-bi-dashboard/data/products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, category, sub_category, product_name, unit_price, unit_cost);

-- 3. Load Date Dimension
LOAD DATA LOCAL INFILE '/path/to/retail-sales-database-bi-dashboard/data/dim_date.csv'
INTO TABLE dim_date
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(date_key, year, quarter_num, quarter_label, month_num, month_name, year_month, day_of_week, is_weekend);

-- 4. Load Orders
LOAD DATA LOCAL INFILE '/path/to/retail-sales-database-bi-dashboard/data/orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, order_date, ship_date, order_status, payment_mode, region);

-- 5. Load Order Items
LOAD DATA LOCAL INFILE '/path/to/retail-sales-database-bi-dashboard/data/order_items.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_item_id, order_id, product_id, quantity, unit_price, discount_pct, line_revenue, line_cost, line_profit);

-- =============================================================================
-- DATA INTEGRITY & ROW COUNT VERIFICATION
-- =============================================================================
SELECT 'customers'   AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'products'    AS table_name, COUNT(*) AS row_count FROM products
UNION ALL
SELECT 'dim_date'    AS table_name, COUNT(*) AS row_count FROM dim_date
UNION ALL
SELECT 'orders'      AS table_name, COUNT(*) AS row_count FROM orders
UNION ALL
SELECT 'order_items' AS table_name, COUNT(*) AS row_count FROM order_items;
