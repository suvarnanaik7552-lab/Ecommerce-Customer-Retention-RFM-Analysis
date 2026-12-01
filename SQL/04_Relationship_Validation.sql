SELECT 'Orders → Customers' AS relationship,
       COUNT(*) AS unmatched_rows
FROM orders o
WHERE NOT EXISTS (
    SELECT 1 FROM customers c
    WHERE c.customer_id = o.customer_id
)

UNION ALL

SELECT 'Order Items → Orders',
       COUNT(*)
FROM order_items oi
WHERE NOT EXISTS (
    SELECT 1 FROM orders o
    WHERE o.order_id = oi.order_id
)

UNION ALL

SELECT 'Orders → Order Items',
       COUNT(*)
FROM orders o
WHERE NOT EXISTS (
    SELECT 1 FROM order_items oi
    WHERE oi.order_id = o.order_id
)

UNION ALL

SELECT 'Order Items → Products',
       COUNT(*)
FROM order_items oi
WHERE NOT EXISTS (
    SELECT 1 FROM products p
    WHERE p.product_id = oi.product_id
)

UNION ALL

SELECT 'Order Items → Sellers',
       COUNT(*)
FROM order_items oi
WHERE NOT EXISTS (
    SELECT 1 FROM sellers s
    WHERE s.seller_id = oi.seller_id
)

UNION ALL

SELECT 'Payments → Orders',
       COUNT(*)
FROM payments p
WHERE NOT EXISTS (
    SELECT 1 FROM orders o
    WHERE o.order_id = p.order_id
)

UNION ALL

SELECT 'Reviews → Orders',
       COUNT(*)
FROM reviews r
WHERE NOT EXISTS (
    SELECT 1 FROM orders o
    WHERE o.order_id = r.order_id
)

UNION ALL

SELECT 'Products → Category Translation',
       COUNT(*)
FROM products p
WHERE NOT EXISTS (
    SELECT 1 FROM category_translation ct
    WHERE ct.product_category_name = p.product_category_name
)

UNION ALL

SELECT 'Customers → Geolocation',
       COUNT(*)
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM geolocation g
    WHERE g.geolocation_zip_code_prefix =
          c.customer_zip_code_prefix
);
