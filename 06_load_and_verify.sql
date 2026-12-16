TRUNCATE TABLE fact_sales, dim_date, dim_user, dim_sku, dim_warehouse;

INSERT INTO dim_date (
    date_key, full_date, year, quarter, month, day_of_month,
    day_name, is_weekend, is_holiday, holiday_name
)
SELECT
    TO_CHAR(dt, 'YYYYMMDD')::INT,
    dt,
    EXTRACT(YEAR FROM dt)::INT,
    EXTRACT(QUARTER FROM dt)::INT,
    EXTRACT(MONTH FROM dt)::INT,
    EXTRACT(DAY FROM dt)::INT,
    TRIM(TO_CHAR(dt, 'Day')),
    EXTRACT(ISODOW FROM dt) IN (6, 7),
    FALSE,
    NULL
FROM generate_series('2018-03-01'::DATE, '2018-03-31'::DATE, '1 day'::INTERVAL) AS g(dt);

INSERT INTO dim_user (
    user_id, user_level, first_order_month, plus, gender, age,
    marital_status, education, city_level, purchase_power
)
SELECT
    user_id,
    user_level,
    first_order_month,
    plus,
    gender,
    age,
    marital_status,
    education,
    city_level,
    purchase_power
FROM (
    SELECT
        user_id,
        user_level,
        first_order_month,
        plus,
        COALESCE(NULLIF(TRIM(gender), ''), 'U') AS gender,
        COALESCE(NULLIF(TRIM(age), ''), 'U') AS age,
        COALESCE(NULLIF(TRIM(marital_status), ''), 'U') AS marital_status,
        education,
        city_level,
        purchase_power,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY user_id) AS rn
    FROM stg_users
    WHERE user_id IS NOT NULL
) t
WHERE rn = 1;

INSERT INTO dim_sku (
    sku_id, type, brand_id, attribute1, attribute2, activate_date, deactivate_date
)
SELECT
    sku_id,
    type,
    brand_id,
    attribute1,
    attribute2,
    activate_date,
    deactivate_date
FROM (
    SELECT
        sku_id,
        type,
        brand_id,
        NULLIF(TRIM(attribute1), '') AS attribute1,
        NULLIF(TRIM(attribute2), '') AS attribute2,
        NULLIF(TRIM(activate_date), '') AS activate_date,
        NULLIF(TRIM(deactivate_date), '') AS deactivate_date,
        ROW_NUMBER() OVER (
            PARTITION BY sku_id
            ORDER BY type NULLS LAST, brand_id NULLS LAST, activate_date NULLS LAST
        ) AS rn
    FROM stg_skus
    WHERE sku_id IS NOT NULL
) s
WHERE rn = 1;

INSERT INTO dim_warehouse (dc_id, region_id, is_central_hub)
SELECT
    dc_id,
    MIN(region_id),
    COALESCE(BOOL_OR(dc_id = region_id), FALSE)
FROM (
    SELECT dc_id, region_id FROM stg_network WHERE dc_id IS NOT NULL
    UNION
    SELECT DISTINCT dc_ori::INT, NULL::INT FROM stg_orders_clean WHERE dc_ori IS NOT NULL
    UNION
    SELECT DISTINCT dc_des::INT, NULL::INT FROM stg_orders_clean WHERE dc_des IS NOT NULL
) w
GROUP BY dc_id;

INSERT INTO fact_sales (
    order_id, date_key, user_key, sku_key, dc_ori_key, dc_des_key,
    order_time, order_type, promise_days, quantity,
    original_unit_price, final_unit_price,
    direct_discount_per_unit, quantity_discount_per_unit,
    bundle_discount_per_unit, coupon_discount_per_unit,
    total_discount_amount, gross_sales_amount, net_sales_amount, gift_item
)
SELECT
    o.order_id,
    TO_CHAR(o.order_date::DATE, 'YYYYMMDD')::INT AS date_key,
    u.user_key,
    s.sku_key,
    w_ori.dc_key AS dc_ori_key,
    w_des.dc_key AS dc_des_key,
    o.order_time,
    o.type AS order_type,
    CASE WHEN o.promise ~ '^[0-9]+$' THEN o.promise::INT ELSE NULL END AS promise_days,
    o.quantity,
    COALESCE(o.original_unit_price, 0),
    COALESCE(o.final_unit_price, 0),
    COALESCE(o.direct_discount_per_unit, 0),
    COALESCE(o.quantity_discount_per_unit, 0),
    COALESCE(o.bundle_discount_per_unit, 0),
    COALESCE(o.coupon_discount_per_unit, 0),
    (
        COALESCE(o.direct_discount_per_unit, 0)
        + COALESCE(o.quantity_discount_per_unit, 0)
        + COALESCE(o.bundle_discount_per_unit, 0)
        + COALESCE(o.coupon_discount_per_unit, 0)
    ) * o.quantity AS total_discount_amount,
    COALESCE(o.original_unit_price, 0) * o.quantity AS gross_sales_amount,
    COALESCE(o.final_unit_price, 0) * o.quantity AS net_sales_amount,
    COALESCE(o.gift_item, 0)
FROM stg_orders_clean o
JOIN dim_user u ON o.user_id = u.user_id
JOIN dim_sku s ON o.sku_id = s.sku_id
JOIN dim_warehouse w_ori ON o.dc_ori = w_ori.dc_id
LEFT JOIN dim_warehouse w_des ON o.dc_des = w_des.dc_id;

-- 1. Row count reconciliation
SELECT 'Source (raw)' AS source, COUNT(*) AS row_count FROM stg_orders
UNION ALL
SELECT 'Fact Table', COUNT(*) FROM fact_sales;

-- 2. Orphan record check (should return 0)
SELECT COUNT(*) AS orphan_sku_count
FROM fact_sales f
LEFT JOIN dim_sku s ON f.sku_key = s.sku_key
WHERE s.sku_key IS NULL;

-- 3. Date range check
SELECT MIN(date_key) AS min_date_key, MAX(date_key) AS max_date_key FROM fact_sales;
