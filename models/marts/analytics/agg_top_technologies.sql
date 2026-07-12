{{ config(
    materialized='table'
) }}

SELECT

    s.skill_name,

    COUNT(f.job_id) AS job_count

FROM {{ ref('fact_job_skills') }} f

JOIN {{ ref('dim_skill') }} s
    ON f.skill_key = s.skill_key

GROUP BY
    s.skill_name

ORDER BY
    job_count DESC