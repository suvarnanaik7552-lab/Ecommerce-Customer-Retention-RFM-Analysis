SELECT
    'Orders' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_ids,
    COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_ids
FROM orders

UNION ALL

SELECT
    'Customers',
    COUNT(*),
    COUNT(DISTINCT customer_id),
    COUNT(*) - COUNT(DISTINCT customer_id)
FROM customers

UNION ALL

SELECT
    'Order Items',
    COUNT(*),
    COUNT(DISTINCT (order_id, order_item_id)),
    COUNT(*) - COUNT(DISTINCT (order_id, order_item_id))
FROM order_items

UNION ALL

SELECT
    'Payments',
    COUNT(*),
    COUNT(DISTINCT (order_id, payment_sequential)),
    COUNT(*) - COUNT(DISTINCT (order_id, payment_sequential))
FROM payments

UNION ALL

SELECT
    'Reviews',
    COUNT(*),
    COUNT(DISTINCT review_id),
    COUNT(*) - COUNT(DISTINCT review_id)
FROM reviews

UNION ALL

SELECT
    'Products',
    COUNT(*),
    COUNT(DISTINCT product_id),
    COUNT(*) - COUNT(DISTINCT product_id)
FROM products

UNION ALL

SELECT
    'Sellers',
    COUNT(*),
    COUNT(DISTINCT seller_id),
    COUNT(*) - COUNT(DISTINCT seller_id)
FROM sellers

UNION ALL

SELECT
    'Geolocation',
    COUNT(*),
    COUNT(DISTINCT (geolocation_zip_code_prefix, geolocation_lat, geolocation_lng, geolocation_city, geolocation_state)),
    COUNT(*) - COUNT(DISTINCT (geolocation_zip_code_prefix, geolocation_lat, geolocation_lng, geolocation_city, geolocation_state))
FROM geolocation

UNION ALL

SELECT
    'Category Translation',
    COUNT(*),
    COUNT(DISTINCT product_category_name),
    COUNT(*) - COUNT(DISTINCT product_category_name)
FROM category_translation;

-- Check Reviews duplicates
SELECT
    review_id,
    COUNT(*) AS occurrences
FROM reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 20;

-- Geolocation duplicates
SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state,
    COUNT(*) AS occurrences
FROM geolocation
GROUP BY
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 20;

-- 1. Reviews — 814 duplicate IDs
SELECT *
FROM reviews
WHERE review_id IN (
    SELECT review_id
    FROM reviews
    GROUP BY review_id
    HAVING COUNT(*) > 1
)
ORDER BY review_id
LIMIT 30;

-- Check correct unique key
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (review_id, order_id)) AS unique_review_order_pairs,
    COUNT(*) - COUNT(DISTINCT (review_id, order_id))
        AS duplicate_review_order_pairs
FROM reviews;

-- Geolocation validation
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT geolocation_zip_code_prefix) AS unique_zip_codes
FROM geolocation;

-- Check ZIP code duplicates
SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS occurrences
FROM geolocation
GROUP BY geolocation_zip_code_prefix
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 20;

