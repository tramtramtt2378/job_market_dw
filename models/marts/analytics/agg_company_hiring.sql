{{ config(
    materialized='table'
) }}

SELECT

    c.company_name_clean,

    COUNT(f.job_id) AS job_count,

    COUNT(DISTINCT f.core_role) AS role_count,

    AVG(f.salary_min_vnd) AS avg_salary_min_vnd,

    AVG(f.salary_max_vnd) AS avg_salary_max_vnd

FROM {{ ref('fact_jobs') }} f

JOIN {{ ref('dim_company') }} c
    ON f.company_key = c.company_key

GROUP BY
    c.company_name_clean

ORDER BY
    job_count DESC