{{ config(
    materialized='view'
) }}

WITH base AS (

    SELECT
        *
    FROM {{ ref('int_title_parsed') }}

)

SELECT

    *,

    ----------------------------------------------------------------------------
    -- Core Role Classification
    ----------------------------------------------------------------------------

    CASE

        ------------------------------------------------------------------------
        -- Data Analyst
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(job_title_clean),
            r'data analyst'
        )
        THEN 'Data Analyst'

        ------------------------------------------------------------------------
        -- Business Analyst
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(job_title_clean),
            r'business analyst|\bba\b'
        )
        THEN 'Business Analyst'

        ------------------------------------------------------------------------
        -- BI Developer
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(job_title_clean),
            r'bi developer|business intelligence'
        )
        THEN 'BI Developer'

        ------------------------------------------------------------------------
        -- Data Engineer
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(job_title_clean),
            r'data engineer|etl developer'
        )
        THEN 'Data Engineer'

        ------------------------------------------------------------------------
        -- Data Scientist
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(job_title_clean),
            r'data scientist'
        )
        THEN 'Data Scientist'

        ------------------------------------------------------------------------
        -- Machine Learning Engineer
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(job_title_clean),
            r'machine learning|ml engineer'
        )
        THEN 'Machine Learning Engineer'

        ------------------------------------------------------------------------
        -- AI Engineer
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(job_title_clean),
            r'ai engineer|artificial intelligence'
        )
        THEN 'AI Engineer'

        ------------------------------------------------------------------------
        -- Analytics Engineer
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(job_title_clean),
            r'analytics engineer'
        )
        THEN 'Analytics Engineer'

        ------------------------------------------------------------------------
        -- Data Architect
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(job_title_clean),
            r'data architect'
        )
        THEN 'Data Architect'

        ------------------------------------------------------------------------
        -- Database Administrator
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(job_title_clean),
            r'database administrator|\bdba\b'
        )
        THEN 'Database Administrator'

        ------------------------------------------------------------------------
        -- Other Data Roles
        ------------------------------------------------------------------------
        ELSE 'Other Data'

    END AS core_role

FROM base