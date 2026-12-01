SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS null_product_id,

    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS null_category,

    SUM(CASE WHEN product_name_lenght IS NULL THEN 1 ELSE 0 END) AS null_name_length,

    SUM(CASE WHEN product_description_lenght IS NULL THEN 1 ELSE 0 END) AS null_description_length,

    SUM(CASE WHEN product_photos_qty IS NULL THEN 1 ELSE 0 END) AS null_photos_qty,

    SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END) AS null_weight,

    SUM(CASE WHEN product_length_cm IS NULL THEN 1 ELSE 0 END) AS null_length,

    SUM(CASE WHEN product_height_cm IS NULL THEN 1 ELSE 0 END) AS null_height,

    SUM(CASE WHEN product_width_cm IS NULL THEN 1 ELSE 0 END) AS null_width

FROM products;
