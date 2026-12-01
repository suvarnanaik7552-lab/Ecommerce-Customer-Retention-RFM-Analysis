-- 1. Orders – Status & Date Validation
-- 1. Order Status
SELECT 'Orders - Invalid Status' AS check_name, COUNT(*) AS issue_count
FROM orders
WHERE order_status NOT IN (
    'delivered', 'shipped', 'canceled', 'unavailable',
    'invoiced', 'processing', 'created', 'approved'
)

UNION ALL

-- 2. Invalid Order Dates
SELECT 'Orders - Invalid Date Sequence', COUNT(*)
FROM orders
WHERE order_purchase_timestamp > order_approved_at
   OR order_approved_at > order_delivered_carrier_date
   OR order_delivered_carrier_date > order_delivered_customer_date;

   -- 2. Customers – ZIP Code Validation
   SELECT
    'Customers - Invalid ZIP Length' AS check_name,
    COUNT(*) AS issue_count
FROM customers
WHERE LENGTH(TRIM(customer_zip_code_prefix)) <> 5
   OR customer_zip_code_prefix !~ '^[0-9]{5}$';

   -- 3. Order Items – Price Validation
   SELECT 'Order Items - Invalid Price' AS check_name, COUNT(*) AS issue_count
FROM order_items
WHERE price <= 0

UNION ALL

SELECT 'Order Items - Negative Freight', COUNT(*)
FROM order_items
WHERE freight_value < 0

UNION ALL

SELECT 'Order Items - Invalid Item ID', COUNT(*)
FROM order_items
WHERE order_item_id <= 0;

-- 4. Payments – Payment Validation
SELECT 'Payments - Invalid Payment Value' AS check_name, COUNT(*) AS issue_count
FROM payments
WHERE payment_value < 0

UNION ALL

SELECT 'Payments - Invalid Installments', COUNT(*)
FROM payments
WHERE payment_installments < 0

UNION ALL

SELECT 'Payments - Invalid Payment Type', COUNT(*)
FROM payments
WHERE payment_type NOT IN (
    'credit_card', 'debit_card', 'boleto',
    'voucher', 'not_defined'
);

-- 5. Reviews – Score Validation
SELECT 'Reviews - Invalid Score' AS check_name, COUNT(*) AS issue_count
FROM reviews
WHERE review_score NOT BETWEEN 1 AND 5;

-- 6. Products – Dimension Validation
SELECT 'Products - Invalid Weight' AS check_name, COUNT(*) AS issue_count
FROM products
WHERE product_weight_g <= 0

UNION ALL

SELECT 'Products - Invalid Length', COUNT(*)
FROM products
WHERE product_length_cm <= 0

UNION ALL

SELECT 'Products - Invalid Height', COUNT(*)
FROM products
WHERE product_height_cm <= 0

UNION ALL

SELECT 'Products - Invalid Width', COUNT(*)
FROM products
WHERE product_width_cm <= 0;

-- 7. Sellers – ZIP Code Validation
SELECT
    'Sellers - Invalid ZIP Length' AS check_name,
    COUNT(*) AS issue_count
FROM sellers
WHERE LENGTH(TRIM(seller_zip_code_prefix)) <> 5
   OR seller_zip_code_prefix !~ '^[0-9]{5}$';

   -- 8. Geolocation – Coordinate Validation
   SELECT 'Geolocation - Invalid Latitude' AS check_name, COUNT(*) AS issue_count
FROM geolocation
WHERE geolocation_lat NOT BETWEEN -90 AND 90

UNION ALL

SELECT 'Geolocation - Invalid Longitude', COUNT(*)
FROM geolocation
WHERE geolocation_lng NOT BETWEEN -180 AND 180

UNION ALL

SELECT 'Geolocation - Invalid ZIP Length', COUNT(*)
FROM geolocation
WHERE LENGTH(TRIM(geolocation_zip_code_prefix)) <> 5
   OR geolocation_zip_code_prefix !~ '^[0-9]{5}$';

   -- 9. Category Translation – Validation
   SELECT 'Category Translation - Empty Category' AS check_name, COUNT(*) AS issue_count
FROM category_translation
WHERE TRIM(product_category_name) = ''

UNION ALL

SELECT 'Category Translation - Empty English Category', COUNT(*)
FROM category_translation
WHERE TRIM(product_category_name_english) = '';

-- Diagnostic queries
-- A. Orders – Date sequence issue
SELECT
    COUNT(*) FILTER (
        WHERE order_purchase_timestamp > order_approved_at
    ) AS purchase_after_approval,

    COUNT(*) FILTER (
        WHERE order_approved_at > order_delivered_carrier_date
    ) AS approval_after_carrier,

    COUNT(*) FILTER (
        WHERE order_delivered_carrier_date > order_delivered_customer_date
    ) AS carrier_after_customer

FROM orders;

-- B. Products – Weight issue
SELECT
    COUNT(*) AS total_products,
    COUNT(*) FILTER (WHERE product_weight_g IS NULL) AS null_weights,
    COUNT(*) FILTER (WHERE product_weight_g = 0) AS zero_weights,
    COUNT(*) FILTER (WHERE product_weight_g < 0) AS negative_weights
FROM products;

-- C. Sellers – ZIP code issue
SELECT
    LENGTH(TRIM(seller_zip_code_prefix)) AS zip_length,
    COUNT(*) AS total_records
FROM sellers
GROUP BY LENGTH(TRIM(seller_zip_code_prefix))
ORDER BY zip_length;

-- Checking
-- 1. Orders – Date sequence
SELECT
    order_id,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date
FROM orders
WHERE order_approved_at > order_delivered_carrier_date
   OR order_delivered_carrier_date > order_delivered_customer_date
ORDER BY order_id
LIMIT 20;

-- 2. Products – Weight
SELECT *
FROM products
WHERE product_weight_g = 0;

-- 3. Sellers – ZIP code
SELECT
    seller_zip_code_prefix,
    COUNT(*) AS total_records
FROM sellers
WHERE LENGTH(TRIM(seller_zip_code_prefix)) = 4
GROUP BY seller_zip_code_prefix
ORDER BY seller_zip_code_prefix
LIMIT 20;

-- 3. Sellers – 1,027 ZIP codes
-- ZIP length	Records
--4 digits	1,027
--5 digits	2,068
-- Verify before correction

SELECT
    COUNT(*) AS total_short_zip,
    COUNT(*) FILTER (
        WHERE seller_zip_code_prefix ~ '^[0-9]{4}$'
    ) AS four_digit_numeric,
    COUNT(*) FILTER (
        WHERE seller_zip_code_prefix !~ '^[0-9]{0,5}$'
    ) AS other_formats
FROM sellers
WHERE LENGTH(TRIM(seller_zip_code_prefix)) < 5;

-- Step 1: Correct Sellers ZIP codes

UPDATE sellers
SET seller_zip_code_prefix =
    LPAD(TRIM(seller_zip_code_prefix), 5, '0')
WHERE LENGTH(TRIM(seller_zip_code_prefix)) < 5;

-- Step 2: Verify correction
SELECT
    COUNT(*) AS total_sellers,
    COUNT(*) FILTER (
        WHERE LENGTH(seller_zip_code_prefix) <> 5
    ) AS invalid_zip_length
FROM sellers;

-- Next: Recheck Sellers ZIP format
SELECT
    COUNT(*) AS total_sellers,
    COUNT(DISTINCT seller_zip_code_prefix) AS unique_zip_codes,
    COUNT(*) FILTER (
        WHERE seller_zip_code_prefix !~ '^[0-9]{5}$'
    ) AS invalid_zip_codes
FROM sellers;
