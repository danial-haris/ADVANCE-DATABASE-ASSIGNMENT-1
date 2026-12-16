CREATE TABLE IF NOT EXISTS etl_error_log (
    error_id SERIAL PRIMARY KEY,
    source_table VARCHAR(64) NOT NULL,
    record_key VARCHAR(64),
    column_name VARCHAR(64),
    raw_value TEXT,
    cleaned_value TEXT,
    issue_type VARCHAR(128) NOT NULL,
    action_taken VARCHAR(128) NOT NULL,
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELETE FROM stg_orders WHERE order_id = 'SIM_BAD_001';

INSERT INTO stg_orders (
    order_id, user_id, sku_id, order_date, order_time, quantity, type, promise,
    original_unit_price, final_unit_price, direct_discount_per_unit,
    quantity_discount_per_unit, bundle_discount_per_unit, coupon_discount_per_unit,
    gift_item, dc_ori, dc_des
) VALUES (
    'SIM_BAD_001', '000089d6a6', '581d5b54c1', '2018-03-01', '2018-03-01 12:00:00.0',
    -3, 1, '-', 100.0000, 80.0000, 20.0000,
    0.0000, 0.0000, 0.0000, 0, 28, 28
);

SELECT order_id, sku_id, quantity, promise, original_unit_price, final_unit_price
FROM stg_orders
WHERE order_id = 'SIM_BAD_001' OR promise = '-'
LIMIT 5;
