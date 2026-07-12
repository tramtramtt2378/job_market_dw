{{ config(
    materialized='table'
) }}

WITH base AS (

    SELECT *
    FROM {{ ref('int_jobs_deduplicated') }}

),

company AS (

    SELECT
        company_key,
        company_name_clean
    FROM (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY LOWER(company_name_clean)
                ORDER BY company_key
            ) AS rn
        FROM {{ ref('dim_company') }}
    )
    WHERE rn = 1

),

location AS (

    SELECT
        location_key,
        location_clean
    FROM (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY LOWER(location_clean)
                ORDER BY location_key
            ) AS rn
        FROM {{ ref('dim_location') }}
    )
    WHERE rn = 1

),

date_dim AS (

    SELECT
        date_key,
        full_date
    FROM (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY full_date
                ORDER BY date_key
            ) AS rn
        FROM {{ ref('dim_time') }}
    )
    WHERE rn = 1

)

SELECT DISTINCT

    ------------------------------------------------------------------------
    -- PRIMARY KEY
    ------------------------------------------------------------------------
    b.job_id,

    ------------------------------------------------------------------------
    -- FOREIGN KEYS
    ------------------------------------------------------------------------
    c.company_key,
    l.location_key,
    d.date_key,

    ------------------------------------------------------------------------
    -- JOB ATTRIBUTES
    ------------------------------------------------------------------------
    b.job_title_clean,
    b.job_level,
    b.core_role,

    ------------------------------------------------------------------------
    -- FACT MEASURES
    ------------------------------------------------------------------------
    b.salary_min_vnd,
    b.salary_max_vnd,

    ------------------------------------------------------------------------
    -- OTHER INFO
    ------------------------------------------------------------------------
    b.source_platform,

    ------------------------------------------------------------------------
    -- METADATA
    ------------------------------------------------------------------------
    CURRENT_TIMESTAMP() AS _loaded_at

FROM base b

LEFT JOIN company c
    ON LOWER(TRIM(b.company_name_clean)) = LOWER(TRIM(c.company_name_clean))

LEFT JOIN location l
    ON LOWER(TRIM(b.location_clean)) = LOWER(TRIM(l.location_clean))

LEFT JOIN date_dim d
    ON b.posted_date = d.full_date