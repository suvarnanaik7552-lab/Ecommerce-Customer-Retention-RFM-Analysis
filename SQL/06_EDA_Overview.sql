-- Phase 2: SQL Exploratory Data Analysis (EDA)
-- project: E-commerce Customer Retention & RFM Analysis
-- Step 1: Business Overview
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(DISTINCT c.customer_unique_id) AS total_customers,

    COUNT(DISTINCT CASE
        WHEN o.order_status = 'delivered'
        THEN o.order_id
    END) AS delivered_orders,

    COUNT(DISTINCT CASE
        WHEN o.order_status = 'canceled'
        THEN o.order_id
    END) AS canceled_orders,

    MIN(o.order_purchase_timestamp) AS first_order_date,

    MAX(o.order_purchase_timestamp) AS last_order_date

FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id;
