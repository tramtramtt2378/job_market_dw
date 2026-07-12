{{ config(
    materialized='table'
) }}

WITH skills AS (

    SELECT
        job_id,
        skill
    FROM {{ ref('int_skill_normalized') }}

),

dim_skill AS (

    SELECT
        skill_key,
        skill_name
    FROM {{ ref('dim_skill') }}

),

fact_jobs AS (

    SELECT
        job_id,
        date_key
    FROM {{ ref('fact_jobs') }}

)

SELECT

    ----------------------------------------------------------------------------
    -- Foreign Keys
    ----------------------------------------------------------------------------
    s.job_id,
    ds.skill_key,
    fj.date_key,

    ----------------------------------------------------------------------------
    -- Metadata
    ----------------------------------------------------------------------------
    CURRENT_TIMESTAMP() AS _loaded_at

FROM skills s

LEFT JOIN dim_skill ds
    ON LOWER(s.skill) = LOWER(ds.skill_name)

LEFT JOIN fact_jobs fj
    ON s.job_id = fj.job_id
