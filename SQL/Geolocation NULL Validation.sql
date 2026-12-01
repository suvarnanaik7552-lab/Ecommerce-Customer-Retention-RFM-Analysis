SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN geolocation_zip_code_prefix IS NULL THEN 1 ELSE 0 END) AS null_zip_code,

    SUM(CASE WHEN geolocation_lat IS NULL THEN 1 ELSE 0 END) AS null_latitude,

    SUM(CASE WHEN geolocation_lng IS NULL THEN 1 ELSE 0 END) AS null_longitude,

    SUM(CASE WHEN geolocation_city IS NULL THEN 1 ELSE 0 END) AS null_city,

    SUM(CASE WHEN geolocation_state IS NULL THEN 1 ELSE 0 END) AS null_state

FROM geolocation;
