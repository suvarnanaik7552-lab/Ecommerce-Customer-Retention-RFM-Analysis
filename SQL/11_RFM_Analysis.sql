-- Step 1 – Calculate Customer-Level RFM
WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,

        MAX(o.order_purchase_timestamp)::date
            AS last_purchase_date,

        (DATE '2018-10-18'
            - MAX(o.order_purchase_timestamp)::date)
            AS recency,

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
)

SELECT
    customer_unique_id,
    last_purchase_date,
    recency,
    frequency,
    ROUND(monetary::numeric, 2) AS monetary
FROM customer_rfm
ORDER BY recency ASC
LIMIT 10;

-- Step 2 – RFM Scoring
WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,
        (DATE '2018-10-18' -
         MAX(o.order_purchase_timestamp)::date) AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price + oi.freight_value) AS monetary
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

rfm_percentiles AS (
    SELECT *,
        PERCENT_RANK() OVER (ORDER BY recency DESC) AS r_percentile,
        PERCENT_RANK() OVER (ORDER BY frequency ASC) AS f_percentile,
        PERCENT_RANK() OVER (ORDER BY monetary ASC) AS m_percentile
    FROM customer_rfm
),

rfm_scores AS (
    SELECT *,
        CASE
            WHEN r_percentile <= 0.20 THEN 1
            WHEN r_percentile <= 0.40 THEN 2
            WHEN r_percentile <= 0.60 THEN 3
            WHEN r_percentile <= 0.80 THEN 4
            ELSE 5
        END AS r_score,

        CASE
            WHEN f_percentile <= 0.20 THEN 1
            WHEN f_percentile <= 0.40 THEN 2
            WHEN f_percentile <= 0.60 THEN 3
            WHEN f_percentile <= 0.80 THEN 4
            ELSE 5
        END AS f_score,

        CASE
            WHEN m_percentile <= 0.20 THEN 1
            WHEN m_percentile <= 0.40 THEN 2
            WHEN m_percentile <= 0.60 THEN 3
            WHEN m_percentile <= 0.80 THEN 4
            ELSE 5
        END AS m_score
    FROM rfm_percentiles
)

SELECT
    customer_unique_id,
    recency,
    frequency,
    ROUND(monetary::numeric, 2) AS monetary,
    r_score,
    f_score,
    m_score,
    CONCAT(r_score, f_score, m_score) AS rfm_score
FROM rfm_scores
ORDER BY rfm_score DESC, monetary DESC
LIMIT 10;

-- Step 3 – RFM Segment Classification
WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,
        (DATE '2018-10-18' -
         MAX(o.order_purchase_timestamp)::date) AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price + oi.freight_value) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

percentiles AS (
    SELECT *,
        PERCENT_RANK() OVER (ORDER BY recency DESC) AS rp,
        PERCENT_RANK() OVER (ORDER BY frequency ASC) AS fp,
        PERCENT_RANK() OVER (ORDER BY monetary ASC) AS mp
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
),

segments AS (
    SELECT *,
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
    FROM scores
)

SELECT
    customer_segment,
    COUNT(*) AS customer_count
FROM segments
GROUP BY customer_segment
ORDER BY customer_count DESC;

-- Step 4 – Revenue by RFM Segment
WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,
        DATE '2018-10-18' -
            MAX(o.order_purchase_timestamp)::date AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price + oi.freight_value) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

percentiles AS (
    SELECT *,
        PERCENT_RANK() OVER (ORDER BY recency DESC) AS rp,
        PERCENT_RANK() OVER (ORDER BY frequency ASC) AS fp,
        PERCENT_RANK() OVER (ORDER BY monetary ASC) AS mp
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
),

segments AS (
    SELECT *,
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
    FROM scores
)

SELECT
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(SUM(monetary)::numeric, 2) AS total_revenue,
    ROUND(AVG(monetary)::numeric, 2) AS average_revenue
FROM segments
GROUP BY customer_segment
ORDER BY total_revenue DESC;

-- Step 5 – RFM Revenue Contribution Percentage
WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,
        DATE '2018-10-18' -
            MAX(o.order_purchase_timestamp)::date AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price + oi.freight_value) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

percentiles AS (
    SELECT *,
        PERCENT_RANK() OVER (ORDER BY recency DESC) AS rp,
        PERCENT_RANK() OVER (ORDER BY frequency ASC) AS fp,
        PERCENT_RANK() OVER (ORDER BY monetary ASC) AS mp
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
),

segments AS (
    SELECT *,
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
    FROM scores
)

SELECT
    customer_segment,
    ROUND(SUM(monetary)::numeric, 2) AS segment_revenue,
    ROUND(
        100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (),
        2
    ) AS revenue_percentage
FROM segments
GROUP BY customer_segment
ORDER BY revenue_percentage DESC;

-- Step 6 – Final RFM Validation
WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,
        DATE '2018-10-18' -
            MAX(o.order_purchase_timestamp)::date AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price + oi.freight_value) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

percentiles AS (
    SELECT *,
        PERCENT_RANK() OVER (ORDER BY recency DESC) AS rp,
        PERCENT_RANK() OVER (ORDER BY frequency ASC) AS fp,
        PERCENT_RANK() OVER (ORDER BY monetary ASC) AS mp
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
),

segments AS (
    SELECT *,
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
    FROM scores
)

SELECT
    COUNT(*) AS total_customers,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    ROUND(SUM(monetary)::numeric, 2) AS total_revenue,
    COUNT(DISTINCT customer_segment) AS total_segments
FROM segments;
