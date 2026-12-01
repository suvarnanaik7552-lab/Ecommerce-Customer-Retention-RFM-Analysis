SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_id,

    SUM(CASE WHEN customer_unique_id IS NULL THEN 1 ELSE 0 END) AS null_customer_unique_id,

    SUM(CASE WHEN customer_zip_code_prefix IS NULL THEN 1 ELSE 0 END) AS null_zip_code,

    SUM(CASE WHEN customer_city IS NULL THEN 1 ELSE 0 END) AS null_city,

    SUM(CASE WHEN customer_state IS NULL THEN 1 ELSE 0 END) AS null_state

FROM customers;
