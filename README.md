# Amazon Sales Data Transformation & SQL Analysis Pipeline

An end-to-end data pipeline project that takes raw e-commerce transaction data, cleans and transforms it using Python, and loads it into a database for advanced analytical querying with SQL.

## 📌 Project Overview
This project demonstrates a complete data workflow consisting of two main phases:
1. **Data ETL Phase (Python):** Sourced the raw, messy Amazon sales records, handled missing value imputations (context-aware pricing), dropped redundant structures, and cleaned formatting anomalies.
2. **Analytical Layer (SQL):** Imported the cleanly transformed data into an SQL database engine to track daily performance metrics, compute running aggregates, and structure data views optimized for business intelligence.

---

## 📂 Repository Structure
* **data/** * `Amazon Sale Report.csv` — The original, raw transaction data file before processing.
  * `Amazon_Sales_Data.csv` — The final dataset optimized and outputted by the Python script.
* **notebooks/**
  * `Excel Transformation.ipynb` — The Jupyter notebook containing the Pandas cleaning pipeline.
* **sql/**
  * `Amazon_Sales_SQL.sql` — The SQL file containing queries, CTEs, temporary tables, and business views.

---

## 🛠️ Skills & Technologies Demonstrated
* **Python Data Engineering:** Pandas, NumPy, and deep copying.
* **Data Cleansing:** Statistical data imputation (handling missing `Amount` values using localized category medians), structural filtering, dropping redundant data columns (`promotion-ids`), and parsing dates.
* **Advanced SQL Queries:** Common Table Expressions (CTEs), Window Functions (`PARTITION BY`, `OVER`), Aggregate functions, Temporary Tables, Database Views, and logical conditional scripting (`CASE WHEN`).

---

## 📈 Key Metrics Extracted via SQL
* Formulated rolling and cumulative revenue growth metrics over chronological tracking periods.
* Extracted specific order fulfillment distributions (Delivered vs. Cancelled ratios) grouped dynamically by shipping logistics profiles.
* Engineered a decoupled database `View` architecture specifically configured to seamlessly feed downstream visualization dashboards.