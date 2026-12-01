SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN seller_id IS NULL THEN 1 ELSE 0 END) AS null_seller_id,

    SUM(CASE WHEN seller_zip_code_prefix IS NULL THEN 1 ELSE 0 END) AS null_zip_code,
ellers NULL Validation
    SUM(CASE WHEN seller_city IS NULL THEN 1 ELSE 0 END) AS null_city,

    SUM(CASE WHEN seller_state IS NULL THEN 1 ELSE 0 END) AS null_state

FROM sellers;
