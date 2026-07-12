{{ config(
    materialized='table'
) }}

SELECT

    s.skill_name,

    AVG(f.salary_min_vnd) AS avg_salary_min_vnd,

    AVG(f.salary_max_vnd) AS avg_salary_max_vnd,

    COUNT(DISTINCT f.job_id) AS job_count

FROM {{ ref('fact_jobs') }} f

JOIN {{ ref('fact_job_skills') }} fs
    ON f.job_id = fs.job_id

JOIN {{ ref('dim_skill') }} s
    ON fs.skill_key = s.skill_key

WHERE
    f.salary_min_vnd IS NOT NULL
    AND f.salary_max_vnd IS NOT NULL

GROUP BY
    s.skill_name

ORDER BY
    avg_salary_max_vnd DESC