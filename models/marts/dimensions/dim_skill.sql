{{ config(
    materialized='table'
) }}

WITH skills AS (

    SELECT DISTINCT
        TRIM(skill) AS skill_name
    FROM {{ ref('int_skill_normalized') }}
    WHERE skill IS NOT NULL
      AND TRIM(skill) <> ''

)

SELECT

    TO_HEX(MD5(skill_name)) AS skill_key,
    skill_name,
    CURRENT_TIMESTAMP() AS _loaded_at

FROM skills