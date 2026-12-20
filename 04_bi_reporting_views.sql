-- =============================================================================
-- File: 04_bi_reporting_views.sql
-- Project: Retail Sales Database & BI Dashboard
-- Author: Adesh Punde
-- Description:
--     Creates clean reporting views optimized for direct import into Power BI
--     and Excel Power Query using Star Schema design principles.
-- =============================================================================

USE retail_sales_db;

-- 1. Central Fact View for Power BI (Star Schema Grain: Order Line Item)
CREATE OR REPLACE VIEW vw_fact_sales AS
SELECT
    oi.order_item_id,
    o.order_id,
    o.customer_id,
    oi.product_id,
    o.order_date,
    o.ship_date,
    DATEDIFF(o.ship_date, o.order_date) AS delivery_days,
    o.order_status,
    o.payment_mode,
    o.region,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    oi.line_revenue,
    oi.line_cost,
    oi.line_profit
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered';

-- 2. Category Performance Summary View
CREATE OR REPLACE VIEW vw_category_performance AS
SELECT
    p.category,
    p.sub_category,
    COUNT(DISTINCT f.order_id)     AS total_orders,
    SUM(f.quantity)                AS units_sold,
    ROUND(SUM(f.line_revenue), 2)  AS total_revenue,
    ROUND(SUM(f.line_profit), 2)   AS total_profit,
    ROUND(SUM(f.line_profit) * 100.0 / NULLIF(SUM(f.line_revenue), 0), 2) AS profit_margin_pct
FROM vw_fact_sales f
INNER JOIN products p ON f.product_id = p.product_id
GROUP BY p.category, p.sub_category;

-- 3. Customer Order Count & Lifetime Value View
CREATE OR REPLACE VIEW vw_customer_order_summary AS
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    c.region,
    c.city,
    COUNT(DISTINCT f.order_id)                AS order_count,
    COALESCE(SUM(f.quantity), 0)              AS total_units,
    ROUND(COALESCE(SUM(f.line_revenue), 0), 2) AS lifetime_revenue,
    ROUND(COALESCE(SUM(f.line_profit), 0), 2)  AS lifetime_profit
FROM customers c
LEFT JOIN vw_fact_sales f ON c.customer_id = f.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment, c.region, c.city;

-- 4. Monthly KPI Trend View
CREATE OR REPLACE VIEW vw_monthly_sales_kpis AS
SELECT
    d.year_month,
    d.year,
    d.quarter_label,
    d.month_num,
    d.month_name,
    f.region,
    COUNT(DISTINCT f.order_id)    AS total_orders,
    SUM(f.quantity)               AS units_sold,
    ROUND(SUM(f.line_revenue), 2) AS total_revenue,
    ROUND(SUM(f.line_profit), 2)  AS total_profit
FROM vw_fact_sales f
INNER JOIN dim_date d ON f.order_date = d.date_key
GROUP BY d.year_month, d.year, d.quarter_label, d.month_num, d.month_name, f.region;
