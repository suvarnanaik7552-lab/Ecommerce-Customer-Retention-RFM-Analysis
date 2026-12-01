SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS null_order_id,

    SUM(CASE WHEN order_item_id IS NULL THEN 1 ELSE 0 END) AS null_order_item_id,

    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS null_product_id,

    SUM(CASE WHEN seller_id IS NULL THEN 1 ELSE 0 END) AS null_seller_id,

    SUM(CASE WHEN shipping_limit_date IS NULL THEN 1 ELSE 0 END) AS null_shipping_date,

    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) AS null_price,

    SUM(CASE WHEN freight_value IS NULL THEN 1 ELSE 0 END) AS null_freight

FROM order_items;
