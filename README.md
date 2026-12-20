# Retail Sales Database & BI Dashboard

An end-to-end **Relational Database Design, SQL Analytics, Excel BI, and Power BI Dashboard** project built with **MySQL 8.0, Microsoft Excel, and Power BI (Star Schema & DAX)**. This project structures retail operations across normalized tables (`customers`, `products`, `orders`, `order_items`, and `dim_date`), queries business KPIs using SQL `JOIN` and `GROUP BY` statements, and delivers interactive BI reporting with KPI cards and Date/Region slicers.

---

## Business Problem
Unstructured flat spreadsheets cause duplicate customer records, inconsistent product pricing, and slow reporting. This project solves that by:
- Designing a normalized **MySQL relational schema** enforcing Primary Keys, Foreign Keys, and Check Constraints across **6,000 orders** and **10,753 order line items**.
- Writing reusable **SQL analytical queries and views** to compute category-wise revenue, customer order counts, regional performance, and YoY growth.
- Modeling a **Star Schema** in **Excel & Power BI** with explicit DAX measures, executive KPI cards, and interactive Date & Region slicers.

---

## Tech Stack
- **Database & Querying:** MySQL 8.0 (DDL, DML, `INNER JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING`, CTEs, Window Functions, Views)
- **Spreadsheets & Formulas:** Microsoft Excel (`SUMIF`, `COUNTIF`, Dynamic KPI Summary, Native Charts)
- **Business Intelligence:** Power BI Desktop (Star Schema, `1:*` Single-Direction Filtering, `DimDate`, DAX Time Intelligence)

---

## Project Structure
```text
retail-sales-database-bi-dashboard/
├── data/
│   ├── customers.csv                      # 1,200 customers (Dimension)
│   ├── products.csv                       # 60 products across 6 categories (Dimension)
│   ├── orders.csv                         # 6,000 retail orders, 2024–2025 (Header)
│   ├── order_items.csv                    # 10,753 order line items (Fact)
│   └── dim_date.csv                       # 731-day calendar dimension (2024–2025)
├── sql/
│   ├── 01_schema_design.sql               # MySQL DDL: tables, PKs, FKs, constraints, indexes
│   ├── 02_load_data.sql                   # CSV bulk load script & row-count checks
│   ├── 03_analytical_queries.sql          # 10 business SQL queries (JOIN, GROUP BY, CTE, LAG)
│   └── 04_bi_reporting_views.sql          # 4 Power BI–ready SQL views
├── excel/
│   └── retail_sales_bi_workbook.xlsx      # Formula-driven Excel BI dashboard + native charts
├── powerbi/
│   ├── dax_measures.dax                   # 19 explicit DAX measures (KPIs, Retention, YoY/YTD)
│   └── powerbi_setup_guide.md             # Step-by-step Star Schema & Power BI canvas guide
├── outputs/
│   ├── query_01_category_revenue.csv      # Verified SQL output: Category revenue & profit
│   ├── query_02_regional_performance.csv  # Verified SQL output: Regional sales & AOV
│   ├── query_03_monthly_sales_trend.csv   # Verified SQL output: 24-month revenue trend
│   ├── query_04_top_50_customers.csv      # Verified SQL output: Customer order counts & LTV
│   └── query_05_top_10_products.csv       # Verified SQL output: Top 10 best-selling products
├── visualizations/
│   ├── 01_er_diagram.png
│   ├── 02_powerbi_dashboard_preview.png
│   ├── 03_category_revenue_profit.png
│   └── 04_regional_customer_orders.png
├── .gitignore
└── README.md
```

---

## Database Architecture (ER Diagram)
The schema follows **Third Normal Form (3NF)** for transactional integrity in MySQL and exposes a clean `vw_fact_sales` view for **Star Schema** analytics in Power BI:

![Relational Database ER Diagram](visualizations/01_er_diagram.png)

---

## Executive BI Dashboard Preview
Built with a **Left Slicer Panel (Date Range, Year, Region, Segment)**, **5 Top-Fold KPI Cards**, and cross-filtered visuals for trend, category, regional, and top-customer tracking:

![Power BI Executive Dashboard Preview](visualizations/02_powerbi_dashboard_preview.png)

---

## Verified KPI Snapshot (Delivered Orders: Jan 2024 – Dec 2025)

| Metric | Value |
| :--- | :--- |
| **Total Revenue** | INR 103,474,383.40 |
| **Total Profit** | INR 24,694,723.40 |
| **Overall Profit Margin** | 23.87% |
| **Delivered Orders** | 5,596 |
| **Total Units Sold** | 17,240 |
| **Average Order Value (AOV)** | INR 18,490.78 |
| **Active Customers** | 1,078 (912 Repeat Buyers / 84.60% Repeat Rate) |
| **YoY Revenue Growth (2024 → 2025)** | +18.02% (INR 47.46M → INR 56.01M) |

---

## SQL Analytical Highlights

### 1. Category-Wise Revenue vs. Profit Margin (`JOIN` + `GROUP BY`)
```sql
SELECT
    p.category,
    COUNT(DISTINCT o.order_id)                                   AS total_orders,
    ROUND(SUM(oi.line_revenue), 2)                               AS total_revenue,
    ROUND(SUM(oi.line_profit), 2)                                AS total_profit,
    ROUND(SUM(oi.line_profit) * 100.0 / SUM(oi.line_revenue), 2) AS profit_margin_pct
FROM order_items oi
INNER JOIN orders o   ON oi.order_id   = o.order_id
INNER JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY total_revenue DESC;
```

| Category | Orders | Units Sold | Total Revenue (INR) | Total Profit (INR) | Profit Margin | Revenue Share |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Electronics** | 2,156 | 3,632 | 52,272,347.20 | 8,741,097.20 | 16.72% | 50.52% |
| **Furniture** | 953 | 1,377 | 18,197,101.55 | 4,191,601.55 | 23.03% | 17.59% |
| **Home & Kitchen** | 1,606 | 3,139 | 11,973,981.05 | 3,712,331.05 | 31.00% | 11.57% |
| **Apparel** | 1,777 | 3,576 | 9,681,921.25 | 3,893,441.25 | 40.21% | 9.36% |
| **Beauty & Personal Care** | 1,506 | 3,268 | 5,974,935.25 | 2,574,905.25 | 43.10% | 5.77% |
| **Office Supplies** | 1,120 | 2,248 | 5,374,097.10 | 1,581,347.10 | 29.43% | 5.19% |

![Category Revenue vs Profit Margin](visualizations/03_category_revenue_profit.png)

### 2. Regional Sales & Customer Order Count Analysis (`LEFT JOIN` + `GROUP BY`)
- **West (INR 35.49M / 34.3%)** and **South (INR 28.52M / 27.6%)** account for **61.9%** of total delivered revenue, while **East (INR 14.41M)** offers the largest regional expansion opportunity.
- **84.60% of active customers** placed 2 or more delivered orders, with **Consumer (57.9%)** and **Corporate (25.9%)** leading revenue volume.

![Regional Revenue and Customer Order Distribution](visualizations/04_regional_customer_orders.png)

---

## How to Run & Explore

### Option 1: Explore the Live Excel BI Workbook
Open `excel/retail_sales_bi_workbook.xlsx` in Microsoft Excel to inspect the formula-driven KPI cards, `SUMIF`/`COUNTIF` summary tables, monthly trend sheet, top 50 customers, and native charts.

### Option 2: Run the MySQL Database Locally
1. Open **MySQL Workbench** or MySQL CLI and execute `sql/01_schema_design.sql`.
2. Load the 5 CSV files from `data/` using `sql/02_load_data.sql` (or the MySQL Workbench Table Data Import Wizard in parent-to-child order: `customers`, `products`, `dim_date`, `orders`, `order_items`).
3. Run `sql/03_analytical_queries.sql` to reproduce all 10 business reports and `sql/04_bi_reporting_views.sql` to create the BI views.

### Option 3: Build in Power BI Desktop
Follow the step-by-step instructions in `powerbi/powerbi_setup_guide.md` and copy the explicit DAX measures from `powerbi/dax_measures.dax`.

---

## Author
**Adesh Punde**  
Data Analyst | Python | SQL | Power BI | Excel  
- LinkedIn: [linkedin.com/in/adesh-punde](https://www.linkedin.com/in/adesh-punde/)
- Email: adeshpunde1234@gmail.com
