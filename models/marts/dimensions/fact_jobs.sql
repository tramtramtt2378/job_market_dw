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
    FROM {{ ref('dim_company') }}

),

location AS (

    SELECT
        location_key,
        location_clean
    FROM {{ ref('dim_location') }}

),

date_dim AS (

    SELECT
        date_key,
        full_date
    FROM {{ ref('dim_time') }}

)

SELECT

    ----------------------------------------------------------------------------
    -- Primary Key
    ----------------------------------------------------------------------------
    b.job_id,

    ----------------------------------------------------------------------------
    -- Foreign Keys
    ----------------------------------------------------------------------------
    c.company_key,
    l.location_key,
    d.date_key,

    ----------------------------------------------------------------------------
    -- Business Attributes
    ----------------------------------------------------------------------------
    b.job_title_clean,
    b.job_level,
    b.core_role,

    ----------------------------------------------------------------------------
    -- Measures
    ----------------------------------------------------------------------------
    b.salary_min_vnd,
    b.salary_max_vnd,

    ----------------------------------------------------------------------------
    -- Source
    ----------------------------------------------------------------------------
    b.source_platform,

    ----------------------------------------------------------------------------
    -- Metadata
    ----------------------------------------------------------------------------
    CURRENT_TIMESTAMP() AS _loaded_at

FROM base b

LEFT JOIN company c
    ON LOWER(TRIM(b.company_name_clean))
    = LOWER(TRIM(c.company_name_clean))

LEFT JOIN location l
    ON b.location_clean = l.location_clean

LEFT JOIN date_dim d
    ON b.posted_date = d.full_date