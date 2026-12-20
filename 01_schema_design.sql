-- =============================================================================
-- File: 01_schema_design.sql
-- Project: Retail Sales Database & BI Dashboard
-- Author: Adesh Punde
-- RDBMS: MySQL 8.0+
-- Description:
--     Creates the normalized relational database schema (3NF / Star Schema-ready)
--     with primary keys, foreign key constraints, check constraints, and indexes.
-- =============================================================================

CREATE DATABASE IF NOT EXISTS retail_sales_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE retail_sales_db;

-- Drop tables in dependency order for clean re-runs
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- 1. CUSTOMERS Dimension Table
CREATE TABLE customers (
    customer_id   INT          NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL,
    segment       VARCHAR(40)  NOT NULL,
    region        VARCHAR(30)  NOT NULL,
    city          VARCHAR(60)  NOT NULL,
    signup_date   DATE         NOT NULL,
    CONSTRAINT pk_customers PRIMARY KEY (customer_id),
    CONSTRAINT uq_customers_email UNIQUE (email)
) ENGINE=InnoDB;

-- 2. PRODUCTS Dimension Table
CREATE TABLE products (
    product_id   INT           NOT NULL,
    category     VARCHAR(60)   NOT NULL,
    sub_category VARCHAR(60)   NOT NULL,
    product_name VARCHAR(120)  NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL,
    unit_cost    DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_products PRIMARY KEY (product_id),
    CONSTRAINT chk_products_price CHECK (unit_price > 0),
    CONSTRAINT chk_products_cost  CHECK (unit_cost >= 0)
) ENGINE=InnoDB;

-- 3. DIM_DATE Calendar Dimension Table (for Time Intelligence & Power BI)
CREATE TABLE dim_date (
    date_key      DATE        NOT NULL,
    year          SMALLINT    NOT NULL,
    quarter_num   TINYINT     NOT NULL,
    quarter_label VARCHAR(4)  NOT NULL,
    month_num     TINYINT     NOT NULL,
    month_name    VARCHAR(10) NOT NULL,
    year_month    CHAR(7)     NOT NULL,
    day_of_week   VARCHAR(10) NOT NULL,
    is_weekend    TINYINT(1)  NOT NULL,
    CONSTRAINT pk_dim_date PRIMARY KEY (date_key)
) ENGINE=InnoDB;

-- 4. ORDERS Header Table
CREATE TABLE orders (
    order_id     INT         NOT NULL,
    customer_id  INT         NOT NULL,
    order_date   DATE        NOT NULL,
    ship_date    DATE        NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    payment_mode VARCHAR(30) NOT NULL,
    region       VARCHAR(30) NOT NULL,
    CONSTRAINT pk_orders PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_orders_date FOREIGN KEY (order_date)
        REFERENCES dim_date(date_key)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_orders_dates CHECK (ship_date >= order_date)
) ENGINE=InnoDB;

-- 5. ORDER_ITEMS Fact Table (Line-Item Grain)
CREATE TABLE order_items (
    order_item_id INT           NOT NULL,
    order_id      INT           NOT NULL,
    product_id    INT           NOT NULL,
    quantity      INT           NOT NULL,
    unit_price    DECIMAL(10,2) NOT NULL,
    discount_pct  DECIMAL(4,2)  NOT NULL DEFAULT 0.00,
    line_revenue  DECIMAL(12,2) NOT NULL,
    line_cost     DECIMAL(12,2) NOT NULL,
    line_profit   DECIMAL(12,2) NOT NULL,
    CONSTRAINT pk_order_items PRIMARY KEY (order_item_id),
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_order_items_qty CHECK (quantity > 0),
    CONSTRAINT chk_order_items_disc CHECK (discount_pct >= 0.00 AND discount_pct <= 1.00)
) ENGINE=InnoDB;

-- Performance Indexes for JOIN, GROUP BY, and Power BI Slicer Filtering
CREATE INDEX idx_customers_region    ON customers(region);
CREATE INDEX idx_customers_segment   ON customers(segment);
CREATE INDEX idx_products_category   ON products(category, sub_category);
CREATE INDEX idx_orders_customer     ON orders(customer_id);
CREATE INDEX idx_orders_date_region  ON orders(order_date, region, order_status);
CREATE INDEX idx_order_items_order   ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);
