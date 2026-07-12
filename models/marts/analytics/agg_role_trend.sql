{{ config(
    materialized='table'
) }}

SELECT

    d.year,
    d.month,

    f.core_role,

    COUNT(f.job_id) AS job_count

FROM {{ ref('fact_jobs') }} f

JOIN {{ ref('dim_time') }} d
    ON f.date_key = d.date_key

GROUP BY

    d.year,
    d.month,
    f.core_role

ORDER BY

    d.year,
    d.month,
    job_count DESC