SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (
        WHERE LENGTH(customer_zip_code_prefix) < 5
    ) AS short_zip_codes,
    COUNT(*) FILTER (
        WHERE customer_zip_code_prefix = '09790'
    ) AS zip_09790
FROM customers;
