SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS null_category_name,

    SUM(CASE WHEN product_category_name_english IS NULL THEN 1 ELSE 0 END) AS null_english_name

FROM category_translation;
