SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN review_id IS NULL THEN 1 ELSE 0 END) AS null_review_id,

    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS null_order_id,

    SUM(CASE WHEN review_score IS NULL THEN 1 ELSE 0 END) AS null_review_score,

    SUM(CASE WHEN review_comment_title IS NULL THEN 1 ELSE 0 END) AS null_review_title,

    SUM(CASE WHEN review_comment_message IS NULL THEN 1 ELSE 0 END) AS null_review_message,

    SUM(CASE WHEN review_creation_date IS NULL THEN 1 ELSE 0 END) AS null_creation_date,

    SUM(CASE WHEN review_answer_timestamp IS NULL THEN 1 ELSE 0 END) AS null_answer_timestamp

FROM reviews;
