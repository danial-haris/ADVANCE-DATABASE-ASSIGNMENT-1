TRUNCATE TABLE etl_error_log RESTART IDENTITY;

INSERT INTO etl_error_log (
    source_table, record_key, column_name, raw_value, cleaned_value, issue_type, action_taken
)
SELECT
    'stg_orders',
    order_id,
    'quantity',
    quantity::TEXT,
    ABS(quantity)::TEXT,
    'Negative or zero order quantity',
    'Converted to absolute quantity in stg_orders_clean'
FROM stg_orders
WHERE quantity <= 0;

INSERT INTO etl_error_log (
    source_table, record_key, column_name, raw_value, cleaned_value, issue_type, action_taken
)
SELECT
    'stg_orders',
    order_id,
    'promise',
    promise,
    'NULL',
    'Invalid sentinel dash in promise days',
    'Normalized promise = ''-'' to NULL in stg_orders_clean'
FROM stg_orders
WHERE order_id = 'SIM_BAD_001' AND promise = '-';

DROP TABLE IF EXISTS stg_orders_clean;
CREATE TABLE stg_orders_clean AS
SELECT
    order_id,
    user_id,
    sku_id,
    order_date,
    order_time,
    CASE WHEN quantity <= 0 THEN ABS(quantity) ELSE quantity END AS quantity,
    type,
    NULLIF(TRIM(promise), '-') AS promise,
    original_unit_price,
    final_unit_price,
    direct_discount_per_unit,
    quantity_discount_per_unit,
    bundle_discount_per_unit,
    coupon_discount_per_unit,
    gift_item,
    dc_ori,
    dc_des
FROM stg_orders;

SELECT order_id, sku_id, quantity, promise, original_unit_price, final_unit_price
FROM stg_orders_clean
WHERE order_id = 'SIM_BAD_001';

SELECT error_id, source_table, record_key, column_name, raw_value, cleaned_value, issue_type, action_taken
FROM etl_error_log
WHERE record_key = 'SIM_BAD_001';
