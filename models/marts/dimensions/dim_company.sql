{{ config(materialized='table') }}

WITH base AS (

    SELECT DISTINCT
        company_name_clean
    FROM {{ ref('int_company_normalized') }}

)

SELECT

    TO_HEX(MD5(company_name_clean)) AS company_key,

    company_name_clean,

    CURRENT_TIMESTAMP() AS _loaded_at

FROM base
WHERE company_name_clean IS NOT NULL