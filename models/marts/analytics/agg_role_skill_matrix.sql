{{ config(
    materialized='table'
) }}

SELECT

    j.core_role,

    s.skill_name,

    COUNT(j.job_id) AS job_count

FROM {{ ref('fact_jobs') }} j

JOIN {{ ref('fact_job_skills') }} fs
    ON j.job_id = fs.job_id

JOIN {{ ref('dim_skill') }} s
    ON fs.skill_key = s.skill_key

GROUP BY

    j.core_role,
    s.skill_name

ORDER BY

    j.core_role,
    job_count DESC