import os
from pathlib import Path
import duckdb

# 1. Create a local profiles.yml for CI runners
profiles_dir = Path.home() / ".dbt"
profiles_dir.mkdir(parents=True, exist_ok=True)
profiles_path = profiles_dir / "profiles.yml"

profiles_path.write_text(
    """olist_analytics:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: dev.duckdb
      threads: 4
""",
    encoding="utf-8",
)

# 2. Populate DuckDB raw schema with realistic test records for CI
con = duckdb.connect("dev.duckdb")
con.execute("CREATE SCHEMA IF NOT EXISTS raw;")

con.execute("""
CREATE OR REPLACE TABLE raw.orders AS SELECT
    'ord_1' AS order_id,
    'cust_1' AS customer_id,
    'delivered' AS order_status,
    '2018-05-10 10:00:00' AS order_purchase_timestamp,
    '2018-05-10 10:15:00' AS order_approved_at,
    '2018-05-11 14:00:00' AS order_delivered_carrier_date,
    '2018-05-15 16:00:00' AS order_delivered_customer_date,
    '2018-05-20 00:00:00' AS order_estimated_delivery_date;
""")

con.execute("""
CREATE OR REPLACE TABLE raw.order_items AS SELECT
    'ord_1' AS order_id,
    1 AS order_item_id,
    'prod_1' AS product_id,
    'sell_1' AS seller_id,
    '2018-05-14 10:00:00' AS shipping_limit_date,
    120.50 AS price,
    18.25 AS freight_value;
""")

con.execute("""
CREATE OR REPLACE TABLE raw.order_payments AS SELECT
    'ord_1' AS order_id,
    1 AS payment_sequential,
    'credit_card' AS payment_type,
    2 AS payment_installments,
    138.75 AS payment_value;
""")

con.execute("""
CREATE OR REPLACE TABLE raw.order_reviews AS SELECT
    'rev_1' AS review_id,
    'ord_1' AS order_id,
    5 AS review_score,
    'Great' AS review_comment_title,
    'Fast delivery' AS review_comment_message,
    '2018-05-16 00:00:00' AS review_creation_date,
    '2018-05-16 12:00:00' AS review_answer_timestamp;
""")

con.execute("""
CREATE OR REPLACE TABLE raw.customers AS SELECT
    'cust_1' AS customer_id,
    'uniq_1' AS customer_unique_id,
    '01310' AS customer_zip_code_prefix,
    'sao paulo' AS customer_city,
    'SP' AS customer_state;
""")

con.execute("""
CREATE OR REPLACE TABLE raw.products AS SELECT
    'prod_1' AS product_id,
    'informatica_acessorios' AS product_category_name,
    40 AS product_name_lenght,
    250 AS product_description_lenght,
    2 AS product_photos_qty,
    500 AS product_weight_g,
    20 AS product_length_cm,
    10 AS product_height_cm,
    15 AS product_width_cm;
""")

con.execute("""
CREATE OR REPLACE TABLE raw.sellers AS SELECT
    'sell_1' AS seller_id,
    '01310' AS seller_zip_code_prefix,
    'sao paulo' AS seller_city,
    'SP' AS seller_state;
""")

con.execute("""
CREATE OR REPLACE TABLE raw.geolocation AS SELECT
    '01310' AS geolocation_zip_code_prefix,
    -23.5614 AS geolocation_lat,
    -46.6559 AS geolocation_lng,
    'sao paulo' AS geolocation_city,
    'SP' AS geolocation_state;
""")

con.execute("""
CREATE OR REPLACE TABLE raw.product_category_name_translation AS SELECT
    'informatica_acessorios' AS product_category_name,
    'computers_accessories' AS product_category_name_english;
""")

con.close()
print("CI DuckDB database and profiles.yml initialized successfully.")