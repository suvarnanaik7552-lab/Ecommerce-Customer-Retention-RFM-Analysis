-- Step 1: Customer Purchase Frequency
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE total_orders = 1
    ) AS one_time_customers,

    COUNT(*) FILTER (
        WHERE total_orders > 1
    ) AS repeat_customers,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE total_orders > 1
        ) / COUNT(*), 2
    ) AS repeat_customer_percentage

FROM customer_orders;

-- Step 2 – Customer Order Frequency Distribution
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    total_orders,
    COUNT(*) AS customer_count
FROM customer_orders
GROUP BY total_orders
ORDER BY total_orders;

-- Step 3 – Top 10 Customers by Order Frequency
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY total_orders DESC, c.customer_unique_id
LIMIT 10;

-- Step 4 – Customer Purchase Frequency Summary
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    ROUND(AVG(total_orders), 2) AS average_orders_per_customer,
    MAX(total_orders) AS maximum_orders,
    MIN(total_orders) AS minimum_orders
FROM customer_orders;


-- Customer Revenue Analysis
WITH customer_revenue AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    customer_unique_id,
    total_orders,
    ROUND(total_revenue::numeric, 2) AS total_revenue
FROM customer_revenue
ORDER BY total_revenue DESC
LIMIT 10;

-- Overall Customer Revenue Summary
WITH customer_revenue AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    COUNT(*) AS total_customers,
    ROUND(SUM(total_revenue)::numeric, 2) AS total_revenue,
    ROUND(AVG(total_revenue)::numeric, 2) AS average_revenue_per_customer,
    ROUND(MAX(total_revenue)::numeric, 2) AS highest_customer_revenue
FROM customer_revenue;

-- Customer Revenue Segmentation
WITH customer_revenue AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    ROUND(
        PERCENTILE_CONT(0.25)
        WITHIN GROUP (ORDER BY total_revenue)::numeric, 2
    ) AS revenue_25th_percentile,

    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY total_revenue)::numeric, 2
    ) AS revenue_median,

    ROUND(
        PERCENTILE_CONT(0.75)
        WITHIN GROUP (ORDER BY total_revenue)::numeric, 2
    ) AS revenue_75th_percentile

FROM customer_revenue;

-- Customer Revenue Segmentation
WITH customer_revenue AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

segmented_customers AS (
    SELECT
        customer_unique_id,
        total_revenue,
        CASE
            WHEN total_revenue <= 63.01
                THEN 'Low Value'
            WHEN total_revenue <= 182.51
                THEN 'Medium Value'
            ELSE 'High Value'
        END AS customer_segment
    FROM customer_revenue
)

SELECT
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(SUM(total_revenue)::numeric, 2) AS segment_revenue,
    ROUND(AVG(total_revenue)::numeric, 2) AS average_revenue
FROM segmented_customers
GROUP BY customer_segment
ORDER BY
    CASE customer_segment
        WHEN 'Low Value' THEN 1
        WHEN 'Medium Value' THEN 2
        WHEN 'High Value' THEN 3
    END;

-- -- Customer Analysis Validation
WITH customer_revenue AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

segmented_customers AS (
    SELECT
        customer_unique_id,
        total_revenue,
        CASE
            WHEN total_revenue <= 63.01 THEN 'Low Value'
            WHEN total_revenue <= 182.51 THEN 'Medium Value'
            ELSE 'High Value'
        END AS customer_segment
    FROM customer_revenue
)

SELECT
    COUNT(*) AS total_customers,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    ROUND(SUM(total_revenue)::numeric, 2) AS total_revenue,
    COUNT(*) FILTER (
        WHERE customer_segment = 'Low Value'
    ) AS low_value_customers,
    COUNT(*) FILTER (
        WHERE customer_segment = 'Medium Value'
    ) AS medium_value_customers,
    COUNT(*) FILTER (
        WHERE customer_segment = 'High Value'
    ) AS high_value_customers
FROM segmented_customers;
