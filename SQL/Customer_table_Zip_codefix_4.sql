UPDATE customers
SET customer_zip_code_prefix =
    LPAD(TRIM(customer_zip_code_prefix), 5, '0')
WHERE LENGTH(TRIM(customer_zip_code_prefix)) < 5;
