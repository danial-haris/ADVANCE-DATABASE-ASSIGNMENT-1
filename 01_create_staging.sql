CREATE TABLE IF NOT EXISTS stg_orders (
    order_id VARCHAR(32),
    user_id VARCHAR(32),
    sku_id VARCHAR(32),
    order_date VARCHAR(20),
    order_time VARCHAR(32),
    quantity INT,
    type INT,
    promise VARCHAR(16),
    original_unit_price NUMERIC(12,4),
    final_unit_price NUMERIC(12,4),
    direct_discount_per_unit NUMERIC(12,4),
    quantity_discount_per_unit NUMERIC(12,4),
    bundle_discount_per_unit NUMERIC(12,4),
    coupon_discount_per_unit NUMERIC(12,4),
    gift_item INT,
    dc_ori INT,
    dc_des INT
);

CREATE TABLE IF NOT EXISTS stg_users (
    user_id VARCHAR(32),
    user_level INT,
    first_order_month VARCHAR(16),
    plus INT,
    gender VARCHAR(8),
    age VARCHAR(16),
    marital_status VARCHAR(8),
    education INT,
    city_level INT,
    purchase_power INT
);

CREATE TABLE IF NOT EXISTS stg_skus (
    sku_id VARCHAR(32),
    type INT,
    brand_id VARCHAR(32),
    attribute1 VARCHAR(16),
    attribute2 VARCHAR(16),
    activate_date VARCHAR(20),
    deactivate_date VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS stg_delivery (
    package_id VARCHAR(32),
    order_id VARCHAR(32),
    type INT,
    ship_out_time VARCHAR(32),
    arr_station_time VARCHAR(32),
    arr_time VARCHAR(32)
);

CREATE TABLE IF NOT EXISTS stg_inventory (
    dc_id INT,
    sku_id VARCHAR(32),
    inv_date VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS stg_network (
    region_id INT,
    dc_id INT
);
