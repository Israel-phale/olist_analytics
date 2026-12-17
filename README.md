# Olist E-Commerce Analytics Engineering Pipeline (dbt + DuckDB)

[![dbt CI](https://github.com/Israel-phale/olist_analytics/actions/workflows/ci.yml/badge.svg)](https://github.com/Israel-phale/olist_analytics/actions/workflows/ci.yml)

An end-to-end analytics engineering project transforming 100,000+ Brazilian e-commerce orders from the **Olist dataset** into a tested, documented **Star Schema** using **dbt Core** and **DuckDB**, complete with incremental modeling and automated CI/CD via **GitHub Actions**.

🔗 **Live Interactive dbt Docs & Lineage Graph:** [View Hosted Documentation](https://github.io)

## 🤖 Available as an AI Agent Skill
Want to run this 3-layer star-schema pipeline (`staging` → `intermediate` → `marts`) on your own custom e-commerce CSV exports using an AI agent?

👉 **[Get the E-Commerce dbt & DuckDB Warehouse Skill on Agensi](https://www.agensi.io/skills/e-commerce-dbt-duckdb-warehouse)**
---

## Architecture

```mermaid
flowchart LR
    A[("Raw CSVs / DuckDB<br/>9 Source Tables")] --> B["Staging Layer<br/>9 Views<br/>Type casting, trimming, renaming"]
    B --> C["Intermediate Layer<br/>3 Views<br/>Payment rollups & item enrichment"]
    C --> D["Marts Layer<br/>Star Schema Tables<br/>dim_customers, dim_products, dim_dates<br/>fct_orders, fct_order_items (incremental)<br/>mart_monthly_performance"]
    D --> E["Quality & Docs<br/>33 Data Tests + Source Freshness<br/>GitHub Actions CI & GitHub Pages"]
```

---

## Business Questions Answered

1. **Revenue & Growth Trends:** How do monthly Gross Merchandise Value (GMV), order volume, and Average Order Value (AOV) evolve across 2016–2018? (`mart_monthly_performance`)
2. **Delivery & Logistics Performance:** What is the average delivery lead time from purchase to customer receipt, and how often do deliveries beat or miss estimated dates? (`fct_orders`)
3. **Product & Category Mix:** Which translated English product categories generate the highest item revenue and freight costs? (`fct_order_items`, `dim_products`)
4. **Customer Retention & Lifetime Value:** What is the repeat purchase rate and lifetime spend across deduplicated `customer_unique_id` accounts? (`dim_customers`)
5. **Payment Behavior:** How are orders split across credit cards, boleto, vouchers, and debit cards, and how do installment counts vary by order value? (`int_order_payments_pivoted`, `fct_orders`)

---

## Data Modeling & Engineering Highlights

* **3-Layer Architecture:**
  * `models/staging/`: 1-to-1 standardized views over 9 raw Olist tables with source freshness checks.
  * `models/intermediate/`: Modular business logic views (`int_order_payments_pivoted`, `int_order_items_enriched`, `int_orders_enriched`) preventing fan-out joins.
  * `models/marts/`: Star schema materialized as DuckDB tables for fast analytical querying.
* **Incremental Processing:** `fct_order_items` uses `materialized='incremental'` with a composite `unique_key=['order_id', 'order_item_id']` and `on_schema_change='fail'` to process ~112k line items efficiently.
* **Automated Data Quality:** 33 schema and relationship tests (`unique`, `not_null`, `accepted_values`, and foreign-key `relationships`) enforced on every build.
* **CI/CD Automation:** Every Pull Request and push to `main` triggers GitHub Actions to run `dbt build --full-refresh`, validate incremental runs, and deploy updated static `dbt docs` to GitHub Pages.

---

## How to Run Locally

```bash
# 1. Clone the repository
git clone https://github.com
cd olist_analytics

# 2. Create and activate a virtual environment
python -m venv venv
# Windows:
venv\Scripts\activate
# macOS/Linux:
source venv/bin/activate

# 3. Install dependencies
pip install dbt-duckdb duckdb

# 4. Load raw Olist CSVs into DuckDB (place CSVs in data/)
python load_raw.py

# 5. Build all models and run all 33 tests
dbt build

# 6. Generate and serve interactive documentation locally
dbt docs generate
dbt docs serve
```
