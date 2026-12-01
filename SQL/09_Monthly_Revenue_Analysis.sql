-- Monthly Revenue Analysis
SELECT
    TO_CHAR(
        DATE_TRUNC('month', o.order_purchase_timestamp),
        'YYYY-MM'
    ) AS order_month,

    COUNT(DISTINCT o.order_id) AS delivered_orders,

    ROUND(SUM(oi.price)::numeric, 2) AS product_revenue,

    ROUND(SUM(oi.freight_value)::numeric, 2) AS freight_revenue,

    ROUND(
        SUM(oi.price + oi.freight_value)::numeric,
        2
    ) AS total_revenue

FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)

ORDER BY DATE_TRUNC('month', o.order_purchase_timestamp);
