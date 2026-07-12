{{ config(
    materialized='table'
) }}

SELECT

    l.location_clean,

    l.region,

    COUNT(f.job_id) AS job_count,

    AVG(f.salary_min_vnd) AS avg_salary_min_vnd,

    AVG(f.salary_max_vnd) AS avg_salary_max_vnd

FROM {{ ref('fact_jobs') }} f

JOIN {{ ref('dim_location') }} l
    ON f.location_key = l.location_key

GROUP BY

    l.location_clean,
    l.region

ORDER BY

    job_count DESC