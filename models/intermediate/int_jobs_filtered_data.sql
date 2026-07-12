{{ config(
    materialized='view'
) }}

WITH base AS (

    SELECT
        *
    FROM {{ ref('int_company_normalized') }}

)

SELECT
    *

FROM base

WHERE core_role IN (

    'Data Analyst',
    'Business Analyst',
    'BI Developer',
    'Data Engineer',
    'Data Scientist',
    'Machine Learning Engineer',
    'AI Engineer',
    'Analytics Engineer',
    'Data Architect',
    'Database Administrator'

)