{{ config(
    materialized='view'
) }}

WITH base AS (

    SELECT
        *
    FROM {{ ref('int_jobs_deduplicated') }}

),

----------------------------------------------------------------------------
-- Extract skills from raw tags
----------------------------------------------------------------------------

tag_skills AS (

    SELECT

        job_id,

        LOWER(tag) AS skill

    FROM base,

    UNNEST(
        SPLIT(COALESCE(raw_skill_tags, ''), ',')
    ) AS tag

    WHERE TRIM(tag) IS NOT NULL
      AND TRIM(tag) != ''

),

----------------------------------------------------------------------------
-- Extract skills from job description
----------------------------------------------------------------------------

text_skills AS (

    SELECT

        job_id,

        skill

    FROM base,

    UNNEST([

        IF(REGEXP_CONTAINS(LOWER(full_text), r'\bpython\b'), 'python', NULL),
        IF(REGEXP_CONTAINS(LOWER(full_text), r'\bsql\b'), 'sql', NULL),
        IF(REGEXP_CONTAINS(LOWER(full_text), r'\bexcel\b'), 'excel', NULL),
        IF(REGEXP_CONTAINS(LOWER(full_text), r'\btableau\b'), 'tableau', NULL),
        IF(REGEXP_CONTAINS(LOWER(full_text), r'\bpower bi\b'), 'power bi', NULL),
        IF(REGEXP_CONTAINS(LOWER(full_text), r'\bspark\b'), 'spark', NULL),
        IF(REGEXP_CONTAINS(LOWER(full_text), r'\bhadoop\b'), 'hadoop', NULL),
        IF(REGEXP_CONTAINS(LOWER(full_text), r'\bairflow\b'), 'airflow', NULL),
        IF(REGEXP_CONTAINS(LOWER(full_text), r'\baws\b'), 'aws', NULL),
        IF(REGEXP_CONTAINS(LOWER(full_text), r'\bgcp\b'), 'gcp', NULL)

    ]) AS skill

),

----------------------------------------------------------------------------
-- Combine all extracted skills
----------------------------------------------------------------------------

all_skills AS (

    SELECT *
    FROM tag_skills

    UNION ALL

    SELECT *
    FROM text_skills

)

SELECT

    job_id,
    skill

FROM all_skills

WHERE skill IS NOT NULL
  AND TRIM(skill) != ''