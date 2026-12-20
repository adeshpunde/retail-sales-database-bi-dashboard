-- =============================================================================
-- File: 03_analytical_queries.sql
-- Project: Retail Sales Database & BI Dashboard
-- Author: Adesh Punde
-- Description:
--     Business intelligence SQL queries using INNER JOIN, LEFT JOIN, GROUP BY,
--     HAVING, CTEs, and Window Functions to analyze category revenue, customer
--     order counts, regional performance, and time-series growth.
-- =============================================================================

USE retail_sales_db;

-- -----------------------------------------------------------------------------
-- QUERY 1: Executive KPI Summary (Delivered Orders)
-- -----------------------------------------------------------------------------
SELECT
    COUNT(DISTINCT o.order_id)                                    AS total_orders,
    COUNT(DISTINCT o.customer_id)                                 AS active_customers,
    SUM(oi.quantity)                                              AS total_units_sold,
    ROUND(SUM(oi.line_revenue), 2)                                AS total_revenue,
    ROUND(SUM(oi.line_profit), 2)                                 AS total_profit,
    ROUND(SUM(oi.line_profit) * 100.0 / SUM(oi.line_revenue), 2)  AS profit_margin_pct,
    ROUND(SUM(oi.line_revenue) / COUNT(DISTINCT o.order_id), 2)   AS avg_order_value
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered';


-- -----------------------------------------------------------------------------
-- QUERY 2: Category-Wise Revenue, Profit, Margin & Share (JOIN + GROUP BY)
-- -----------------------------------------------------------------------------
SELECT
    p.category,
    COUNT(DISTINCT o.order_id)                                    AS total_orders,
    SUM(oi.quantity)                                              AS units_sold,
    ROUND(SUM(oi.line_revenue), 2)                                AS total_revenue,
    ROUND(SUM(oi.line_profit), 2)                                 AS total_profit,
    ROUND(SUM(oi.line_profit) * 100.0 / SUM(oi.line_revenue), 2)  AS profit_margin_pct,
    ROUND(
        SUM(oi.line_revenue) * 100.0 / SUM(SUM(oi.line_revenue)) OVER (),
        2
    )                                                             AS revenue_share_pct
FROM order_items oi
INNER JOIN orders o   ON oi.order_id  = o.order_id
INNER JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY total_revenue DESC;


-- -----------------------------------------------------------------------------
-- QUERY 3: Customer Order Counts & Lifetime Spend (LEFT JOIN + GROUP BY)
-- -----------------------------------------------------------------------------
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    c.region,
    c.city,
    COUNT(DISTINCT o.order_id)                AS order_count,
    COALESCE(SUM(oi.quantity), 0)             AS total_units,
    ROUND(COALESCE(SUM(oi.line_revenue), 0), 2) AS total_spent,
    ROUND(COALESCE(SUM(oi.line_profit), 0), 2)  AS total_profit_generated
FROM customers c
LEFT JOIN orders o
       ON c.customer_id = o.customer_id
      AND o.order_status = 'Delivered'
LEFT JOIN order_items oi
       ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name, c.segment, c.region, c.city
ORDER BY total_spent DESC
LIMIT 25;


-- -----------------------------------------------------------------------------
-- QUERY 4: Repeat vs. One-Time Customer Distribution (CTE + GROUP BY)
-- -----------------------------------------------------------------------------
WITH customer_orders AS (
    SELECT
        c.customer_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM customers c
    LEFT JOIN orders o
           ON c.customer_id = o.customer_id
          AND o.order_status = 'Delivered'
    GROUP BY c.customer_id
)
SELECT
    CASE
        WHEN order_count = 0 THEN '0 Orders (Inactive)'
        WHEN order_count = 1 THEN '1 Order (One-Time)'
        WHEN order_count BETWEEN 2 AND 4 THEN '2-4 Orders (Returning)'
        WHEN order_count BETWEEN 5 AND 9 THEN '5-9 Orders (Loyal)'
        ELSE '10+ Orders (VIP)'
    END AS customer_tier,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers
FROM customer_orders
GROUP BY customer_tier
ORDER BY MIN(order_count);


-- -----------------------------------------------------------------------------
-- QUERY 5: Regional Sales Performance & Average Order Value
-- -----------------------------------------------------------------------------
SELECT
    o.region,
    COUNT(DISTINCT o.customer_id)                                 AS active_customers,
    COUNT(DISTINCT o.order_id)                                    AS total_orders,
    ROUND(SUM(oi.line_revenue), 2)                                AS total_revenue,
    ROUND(SUM(oi.line_profit), 2)                                 AS total_profit,
    ROUND(SUM(oi.line_revenue) / COUNT(DISTINCT o.order_id), 2)   AS avg_order_value,
    ROUND(SUM(oi.line_profit) * 100.0 / SUM(oi.line_revenue), 2)  AS profit_margin_pct
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY o.region
ORDER BY total_revenue DESC;


-- -----------------------------------------------------------------------------
-- QUERY 6: Monthly Revenue & Month-over-Month (MoM) Growth Trend
-- -----------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT
        d.year_month,
        d.year,
        d.quarter_label,
        COUNT(DISTINCT o.order_id)     AS total_orders,
        ROUND(SUM(oi.line_revenue), 2) AS monthly_revenue,
        ROUND(SUM(oi.line_profit), 2)  AS monthly_profit
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN dim_date d     ON o.order_date = d.date_key
    WHERE o.order_status = 'Delivered'
    GROUP BY d.year_month, d.year, d.quarter_label
)
SELECT
    year_month,
    year,
    quarter_label,
    total_orders,
    monthly_revenue,
    monthly_profit,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY year_month))
        * 100.0 / NULLIF(LAG(monthly_revenue) OVER (ORDER BY year_month), 0),
        2
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY year_month;


-- -----------------------------------------------------------------------------
-- QUERY 7: Year-over-Year (YoY) Revenue & Profit Comparison
-- -----------------------------------------------------------------------------
WITH yearly AS (
    SELECT
        d.year,
        COUNT(DISTINCT o.order_id)     AS total_orders,
        ROUND(SUM(oi.line_revenue), 2) AS total_revenue,
        ROUND(SUM(oi.line_profit), 2)  AS total_profit
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN dim_date d     ON o.order_date = d.date_key
    WHERE o.order_status = 'Delivered'
    GROUP BY d.year
)
SELECT
    year,
    total_orders,
    total_revenue,
    total_profit,
    ROUND(
        (total_revenue - LAG(total_revenue) OVER (ORDER BY year))
        * 100.0 / NULLIF(LAG(total_revenue) OVER (ORDER BY year), 0),
        2
    ) AS yoy_revenue_growth_pct
FROM yearly
ORDER BY year;


-- -----------------------------------------------------------------------------
-- QUERY 8: Top 10 Products by Total Revenue
-- -----------------------------------------------------------------------------
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    SUM(oi.quantity)               AS units_sold,
    ROUND(SUM(oi.line_revenue), 2) AS total_revenue,
    ROUND(SUM(oi.line_profit), 2)  AS total_profit
FROM order_items oi
INNER JOIN orders o   ON oi.order_id   = o.order_id
INNER JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.product_id, p.product_name, p.category, p.sub_category
ORDER BY total_revenue DESC
LIMIT 10;


-- -----------------------------------------------------------------------------
-- QUERY 9: Customer Segment Revenue & Profitability
-- -----------------------------------------------------------------------------
SELECT
    c.segment,
    COUNT(DISTINCT c.customer_id)                                 AS active_customers,
    COUNT(DISTINCT o.order_id)                                    AS total_orders,
    ROUND(SUM(oi.line_revenue), 2)                                AS total_revenue,
    ROUND(SUM(oi.line_profit), 2)                                 AS total_profit,
    ROUND(SUM(oi.line_profit) * 100.0 / SUM(oi.line_revenue), 2)  AS profit_margin_pct
FROM customers c
INNER JOIN orders o       ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY c.segment
ORDER BY total_revenue DESC;


-- -----------------------------------------------------------------------------
-- QUERY 10: High-Value Customers (HAVING Clause: 10+ Orders & INR 200K+ Spend)
-- -----------------------------------------------------------------------------
SELECT
    c.customer_id,
    c.customer_name,
    c.region,
    c.segment,
    COUNT(DISTINCT o.order_id)     AS order_count,
    ROUND(SUM(oi.line_revenue), 2) AS lifetime_revenue
FROM customers c
INNER JOIN orders o       ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, c.customer_name, c.region, c.segment
HAVING COUNT(DISTINCT o.order_id) >= 10
   AND SUM(oi.line_revenue) >= 200000
ORDER BY lifetime_revenue DESC;
