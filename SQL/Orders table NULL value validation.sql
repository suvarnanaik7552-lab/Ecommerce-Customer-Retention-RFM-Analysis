SELECT
    COUNT(*) AS total_rows,

    COUNT(*) FILTER (
        WHERE order_id IS NULL
    ) AS null_order_id,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS null_customer_id,

    COUNT(*) FILTER (
        WHERE order_status IS NULL
    ) AS null_order_status,

    COUNT(*) FILTER (
        WHERE order_purchase_timestamp IS NULL
    ) AS null_purchase_timestamp,

    COUNT(*) FILTER (
        WHERE order_approved_at IS NULL
    ) AS null_approved_at,

    COUNT(*) FILTER (
        WHERE order_delivered_carrier_date IS NULL
    ) AS null_carrier_date,

    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NULL
    ) AS null_delivered_date,
n
    COUNT(*) FILTER (
        WHERE order_estimated_delivery_date IS NULL
    ) AS null_estimated_date

FROM orders;
