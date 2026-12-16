\COPY stg_orders FROM '/home/omm/jd_data/JD_order_data.csv' WITH (FORMAT csv, HEADER true);
\COPY stg_users FROM '/home/omm/jd_data/JD_user_data.csv' WITH (FORMAT csv, HEADER true);
\COPY stg_skus FROM '/home/omm/jd_data/JD_sku_data.csv' WITH (FORMAT csv, HEADER true);
\COPY stg_delivery FROM '/home/omm/jd_data/JD_delivery_data.csv' WITH (FORMAT csv, HEADER true);
\COPY stg_inventory FROM '/home/omm/jd_data/JD_inventory_data.csv' WITH (FORMAT csv, HEADER true);
\COPY stg_network FROM '/home/omm/jd_data/JD_network_data.csv' WITH (FORMAT csv, HEADER true);

SELECT 'stg_orders' AS table_name, COUNT(*) AS row_count FROM stg_orders
UNION ALL SELECT 'stg_users', COUNT(*) FROM stg_users
UNION ALL SELECT 'stg_skus', COUNT(*) FROM stg_skus
UNION ALL SELECT 'stg_delivery', COUNT(*) FROM stg_delivery
UNION ALL SELECT 'stg_inventory', COUNT(*) FROM stg_inventory
UNION ALL SELECT 'stg_network', COUNT(*) FROM stg_network;
