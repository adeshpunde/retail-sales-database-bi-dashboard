# Power BI Interactive Dashboard Build Guide

This guide walks through connecting the MySQL database (or CSV exports in `data/`) to **Power BI Desktop** using a clean **Star Schema** data model, explicit DAX measures, KPI cards, and interactive **Date** and **Region** slicers.

---

## 1. Connect Data Source
You have two options in Power BI Desktop (**Home → Get Data**):
- **Option A (MySQL Database):** Select **MySQL database** → connect to `retail_sales_db` → import `vw_fact_sales`, `customers`, `products`, and `dim_date` in **Import** mode.
- **Option B (Local CSV Files):** Import `data/orders.csv`, `data/order_items.csv`, `data/customers.csv`, `data/products.csv`, and `data/dim_date.csv` (filter `orders[order_status] = "Delivered"` in Power Query and merge `orders` + `order_items` into `vw_fact_sales`).

---

## 2. Configure the Star Schema Data Model
In **Model View**, set up **single-direction (`1:*`)** relationships flowing from Dimension tables into the Fact table:

| From (Dimension — `1`) | To (Fact — `*`) | Cardinality | Cross-Filter Direction |
| :--- | :--- | :--- | :--- |
| `dim_date[date_key]` | `vw_fact_sales[order_date]` | One-to-Many (`1:*`) | Single |
| `customers[customer_id]` | `vw_fact_sales[customer_id]` | One-to-Many (`1:*`) | Single |
| `products[product_id]` | `vw_fact_sales[product_id]` | One-to-Many (`1:*`) | Single |

> **Important:** Right-click `dim_date` → **Mark as date table** → select `date_key`. This enables `TOTALYTD` and `SAMEPERIODLASTYEAR` time intelligence accurately.

---

## 3. Add Explicit DAX Measures
1. Go to **Home → Enter Data** and create an empty table named `_Measures` to organize all KPIs cleanly.
2. Copy the DAX formulas from `powerbi/dax_measures.dax` into `_Measures`.
3. Format currency measures as `₹#,##0` (or `INR #,##0`) and percentage measures as `0.0%`.

---

## 4. Dashboard Canvas Layout (16:9 Executive View)

### Left Slicer Panel
- **Date Slicer:** `dim_date[year]` (Tile/Dropdown) + `dim_date[date_key]` (Between Date Range slider).
- **Region Slicer:** `customers[region]` (Vertical List / Tile buttons: West, South, North, East).
- **Segment Slicer:** `customers[segment]` (Consumer, Corporate, Small Business).

### Top KPI Banner (5 Card Visuals)
1. **Total Revenue** (`[Total Revenue]` — INR 103.47M)
2. **Total Profit** (`[Total Profit]` — INR 24.69M)
3. **Profit Margin %** (`[Profit Margin %]` — 23.87%)
4. **Total Orders** (`[Total Orders]` — 5,596)
5. **YoY Revenue Growth** (`[Revenue YoY Growth %]` — +18.02%)

### Main Analytical Visuals
1. **Monthly Revenue & Profit Trend (Line & Area Chart):** Axis = `dim_date[year_month]`, Values = `[Total Revenue]`, `[Total Profit]`.
2. **Revenue & Profit by Category (Clustered Bar Chart):** Axis = `products[category]`, Values = `[Total Revenue]`, `[Total Profit]`.
3. **Regional Revenue Share (Donut / Bar Chart):** Legend = `customers[region]`, Values = `[Total Revenue]`.
4. **Top Customers by Order Count & Spend (Table Visual):** Columns = `customer_name`, `region`, `segment`, `[Total Orders]`, `[Total Revenue]`, `[Profit Margin %]`.
