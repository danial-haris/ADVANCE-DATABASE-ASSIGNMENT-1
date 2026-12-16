-- Task 4.1: Stored Procedure for recurring SKU revenue & volume review by order type (1=1P, 2=3P)
CREATE OR REPLACE PROCEDURE sp_top_skus_by_channel(p_order_type INT)
AS $$
DECLARE
    rec RECORD;
BEGIN
    RAISE NOTICE 'Top 5 SKUs for order_type = %', p_order_type;
    FOR rec IN
        SELECT
            s.sku_id,
            s.brand_id,
            f.order_type,
            SUM(f.quantity) AS total_units,
            ROUND(SUM(f.net_sales_amount), 2) AS total_net_sales,
            ROUND(SUM(f.total_discount_amount), 2) AS total_discounts
        FROM fact_sales f
        JOIN dim_sku s ON f.sku_key = s.sku_key
        WHERE f.order_type = p_order_type
        GROUP BY s.sku_id, s.brand_id, f.order_type
        ORDER BY total_net_sales DESC
        LIMIT 5
    LOOP
        RAISE NOTICE 'SKU=% | Brand=% | Type=% | Units=% | NetSales=% | Discounts=%',
            rec.sku_id, rec.brand_id, rec.order_type, rec.total_units, rec.total_net_sales, rec.total_discounts;
    END LOOP;
END;
$$ LANGUAGE plpgsql;

CALL sp_top_skus_by_channel(1);

SELECT
    s.sku_id,
    s.brand_id,
    f.order_type,
    SUM(f.quantity) AS total_units,
    ROUND(SUM(f.net_sales_amount), 2) AS total_net_sales,
    ROUND(SUM(f.total_discount_amount), 2) AS total_discounts
FROM fact_sales f
JOIN dim_sku s ON f.sku_key = s.sku_key
WHERE f.order_type = 1
GROUP BY s.sku_id, s.brand_id, f.order_type
ORDER BY total_net_sales DESC
LIMIT 5;

-- Task 4.2: Trigger on regular row table (stg_orders_clean) for large order quantities (>= 10)
CREATE TABLE IF NOT EXISTS high_qty_order_alerts (
    alert_id SERIAL PRIMARY KEY,
    order_id VARCHAR(32) NOT NULL,
    sku_id VARCHAR(32) NOT NULL,
    quantity INT NOT NULL,
    extended_final_amount NUMERIC(14,4) NOT NULL,
    alert_reason VARCHAR(128) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION fn_flag_large_order_qty()
RETURNS TRIGGER
AS $$
BEGIN
    IF NEW.quantity >= 10 THEN
        INSERT INTO high_qty_order_alerts (
            order_id, sku_id, quantity, extended_final_amount, alert_reason
        ) VALUES (
            NEW.order_id,
            NEW.sku_id,
            NEW.quantity,
            COALESCE(NEW.final_unit_price, 0) * NEW.quantity,
            'Line quantity >= 10 requires bulk/stock check'
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_flag_large_order_qty ON stg_orders_clean;
CREATE TRIGGER trg_flag_large_order_qty
AFTER INSERT ON stg_orders_clean
FOR EACH ROW
EXECUTE PROCEDURE fn_flag_large_order_qty();

DELETE FROM high_qty_order_alerts WHERE order_id = 'TRIG_TEST_001';
DELETE FROM stg_orders_clean WHERE order_id = 'TRIG_TEST_001';

-- Before screenshot: existing alerts before inserting test order
SELECT COUNT(*) AS alerts_before FROM high_qty_order_alerts;

-- Fire trigger with a test row having quantity = 15
INSERT INTO stg_orders_clean (
    order_id, user_id, sku_id, order_date, order_time, quantity, type, promise,
    original_unit_price, final_unit_price, direct_discount_per_unit,
    quantity_discount_per_unit, bundle_discount_per_unit, coupon_discount_per_unit,
    gift_item, dc_ori, dc_des
) VALUES (
    'TRIG_TEST_001', '000089d6a6', '581d5b54c1', '2018-03-15', '2018-03-15 10:00:00.0',
    15, 1, '2', 100.0000, 85.0000, 15.0000,
    0.0000, 0.0000, 0.0000, 0, 28, 28
);

-- After screenshot: alert inserted automatically by trigger
SELECT alert_id, order_id, sku_id, quantity, extended_final_amount, alert_reason
FROM high_qty_order_alerts
WHERE order_id = 'TRIG_TEST_001';
