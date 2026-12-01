
SELECT
    'orders.order_id' AS column_name,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS null_count,
    (SELECT COUNT(*) FROM (
        SELECT order_id
        FROM orders
        GROUP BY order_id
        HAVING COUNT(*) > 1
    ) d) AS duplicate_groups
FROM orders

UNION ALL

SELECT
    'customers.customer_id',
    COUNT(*) FILTER (WHERE customer_id IS NULL),
    (SELECT COUNT(*) FROM (
        SELECT customer_id
        FROM customers
        GROUP BY customer_id
        HAVING COUNT(*) > 1
    ) d)
FROM customers

UNION ALL

SELECT
    'products.product_id',
    COUNT(*) FILTER (WHERE product_id IS NULL),
    (SELECT COUNT(*) FROM (
        SELECT product_id
        FROM products
        GROUP BY product_id
        HAVING COUNT(*) > 1
    ) d)
FROM products

UNION ALL

SELECT
    'sellers.seller_id',
    COUNT(*) FILTER (WHERE seller_id IS NULL),
    (SELECT COUNT(*) FROM (
        SELECT seller_id
        FROM sellers
        GROUP BY seller_id
        HAVING COUNT(*) > 1
    ) d)
FROM sellers;





