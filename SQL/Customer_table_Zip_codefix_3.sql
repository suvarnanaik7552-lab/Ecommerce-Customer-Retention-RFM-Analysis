SELECT
    COUNT(*) FILTER (
        WHERE LENGTH(TRIM(customer_zip_code_prefix)) > 5
    ) AS over_5_digits,
    COUNT(*) FILTER (
        WHERE TRIM(customer_zip_code_prefix) !~ '^[0-9]+$'
    ) AS non_numeric
FROM customers;
