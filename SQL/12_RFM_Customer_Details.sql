-- Step 1 – Create Final RFM View
CREATE OR REPLACE VIEW public.rfm_customer_details AS

WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,

        MAX(o.order_purchase_timestamp)::date
            AS last_purchase_date,

        DATE '2018-10-18' -
            MAX(o.order_purchase_timestamp)::date
            AS recency_days,

        COUNT(DISTINCT o.order_id)
            AS frequency,

        SUM(oi.price + oi.freight_value)
            AS monetary

    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id
),

percentiles AS (
    SELECT *,
        PERCENT_RANK() OVER (
            ORDER BY recency_days DESC
        ) AS rp,

        PERCENT_RANK() OVER (
            ORDER BY frequency ASC
        ) AS fp,

        PERCENT_RANK() OVER (
            ORDER BY monetary ASC
        ) AS mp

    FROM customer_rfm
),

scores AS (
    SELECT *,
        CASE
            WHEN rp <= 0.20 THEN 1
            WHEN rp <= 0.40 THEN 2
            WHEN rp <= 0.60 THEN 3
            WHEN rp <= 0.80 THEN 4
            ELSE 5
        END AS r_score,

        CASE
            WHEN fp <= 0.20 THEN 1
            WHEN fp <= 0.40 THEN 2
            WHEN fp <= 0.60 THEN 3
            WHEN fp <= 0.80 THEN 4
            ELSE 5
        END AS f_score,

        CASE
            WHEN mp <= 0.20 THEN 1
            WHEN mp <= 0.40 THEN 2
            WHEN mp <= 0.60 THEN 3
            WHEN mp <= 0.80 THEN 4
            ELSE 5
        END AS m_score

    FROM percentiles
)

SELECT
    customer_unique_id,
    last_purchase_date,
    recency_days,
    frequency,
    ROUND(monetary::numeric, 2) AS monetary,
    r_score,
    f_score,
    m_score,

    CONCAT(r_score, f_score, m_score) AS rfm_score,

    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4
            THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3
            THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2
            THEN 'Recent Customers'
        WHEN r_score <= 2 AND f_score >= 3
            THEN 'At Risk'
        WHEN r_score <= 2 AND f_score <= 2
            THEN 'Lost Customers'
        ELSE 'Potential Loyalists'
    END AS customer_segment

FROM scores;

-- Step 2 – Preview the final view
SELECT *
FROM public.rfm_customer_details
ORDER BY recency_days ASC
LIMIT 10;

-- Step 2 – Validate the complete RFM view
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,

    COUNT(*) FILTER (
        WHERE customer_unique_id IS NULL
    ) AS null_customer_ids,

    COUNT(*) FILTER (
        WHERE rfm_score IS NULL
    ) AS null_rfm_scores,

    COUNT(*) FILTER (
        WHERE customer_segment IS NULL
    ) AS null_segments,

    ROUND(SUM(monetary)::numeric, 2) AS total_revenue

FROM public.rfm_customer_details;
