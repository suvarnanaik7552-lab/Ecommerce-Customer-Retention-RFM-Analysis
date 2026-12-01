SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE customer_zip_code_prefix = '09790'
    ) AS zip_09790,
    COUNT(*) FILTER (
        WHERE customer_zip_code_prefix = '9790'
    ) AS zip_9790,
    COUNT(*) FILTER (
        WHERE LENGTH(customer_zip_code_prefix) < 5
    ) AS short_zip_codes
FROM customers;
