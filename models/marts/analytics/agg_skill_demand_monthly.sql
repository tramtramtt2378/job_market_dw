{{ config(
    materialized='table'
) }}

SELECT

    d.year,
    d.month,
    s.skill_name,
    COUNT(*) AS job_count

FROM {{ ref('fact_job_skills') }} f

JOIN {{ ref('dim_time') }} d
    ON f.date_key = d.date_key

JOIN {{ ref('dim_skill') }} s
    ON f.skill_key = s.skill_key

GROUP BY
    d.year,
    d.month,
    s.skill_name

ORDER BY
    d.year,
    d.month,
    job_count DESC