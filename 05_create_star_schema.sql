DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_user;
DROP TABLE IF EXISTS dim_sku;
DROP TABLE IF EXISTS dim_warehouse;

CREATE TABLE dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    year INT NOT NULL,
    quarter INT NOT NULL,
    month INT NOT NULL,
    day_of_month INT NOT NULL,
    day_name VARCHAR(12) NOT NULL,
    is_weekend BOOLEAN NOT NULL,
    is_holiday BOOLEAN NOT NULL,
    holiday_name VARCHAR(64)
) WITH (ORIENTATION = COLUMN);

CREATE TABLE dim_user (
    user_key SERIAL PRIMARY KEY,
    user_id VARCHAR(32) NOT NULL UNIQUE,
    user_level INT,
    first_order_month VARCHAR(16),
    plus INT,
    gender VARCHAR(8),
    age VARCHAR(16),
    marital_status VARCHAR(8),
    education INT,
    city_level INT,
    purchase_power INT
) WITH (ORIENTATION = COLUMN);

CREATE TABLE dim_sku (
    sku_key SERIAL PRIMARY KEY,
    sku_id VARCHAR(32) NOT NULL UNIQUE,
    type INT,
    brand_id VARCHAR(32),
    attribute1 VARCHAR(16),
    attribute2 VARCHAR(16),
    activate_date VARCHAR(20),
    deactivate_date VARCHAR(20)
) WITH (ORIENTATION = COLUMN);

CREATE TABLE dim_warehouse (
    dc_key SERIAL PRIMARY KEY,
    dc_id INT NOT NULL UNIQUE,
    region_id INT,
    is_central_hub BOOLEAN NOT NULL
) WITH (ORIENTATION = COLUMN);

CREATE TABLE fact_sales (
    sales_key BIGSERIAL PRIMARY KEY,
    order_id VARCHAR(32) NOT NULL,
    date_key INT NOT NULL,
    user_key INT NOT NULL,
    sku_key INT NOT NULL,
    dc_ori_key INT NOT NULL,
    dc_des_key INT,
    order_time VARCHAR(32),
    order_type INT,
    promise_days INT,
    quantity INT NOT NULL,
    original_unit_price NUMERIC(12,4) NOT NULL,
    final_unit_price NUMERIC(12,4) NOT NULL,
    direct_discount_per_unit NUMERIC(12,4) NOT NULL,
    quantity_discount_per_unit NUMERIC(12,4) NOT NULL,
    bundle_discount_per_unit NUMERIC(12,4) NOT NULL,
    coupon_discount_per_unit NUMERIC(12,4) NOT NULL,
    total_discount_amount NUMERIC(14,4) NOT NULL,
    gross_sales_amount NUMERIC(14,4) NOT NULL,
    net_sales_amount NUMERIC(14,4) NOT NULL,
    gift_item INT NOT NULL
) WITH (ORIENTATION = COLUMN);
