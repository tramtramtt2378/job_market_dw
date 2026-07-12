{{ config(
    materialized='view'
) }}

WITH source_data AS (

    SELECT
        title,
        company,
        location,
        salary,
        posted_at,
        descriptions,
        requirements,
        tags,
        url,
        year,
        month,
        day

    FROM {{ source('raw_job', 'vietnamworks_raw') }}

)

SELECT

    -------------------------------------------------------------------------
    -- Business Key
    -------------------------------------------------------------------------

    TO_HEX(
        MD5(
            CONCAT(
                LOWER(COALESCE(TRIM(title), '')),
                '|',
                LOWER(COALESCE(TRIM(company), '')),
                '|',
                COALESCE(TRIM(url), '')
            )
        )
    ) AS job_id,

    -------------------------------------------------------------------------
    -- Raw Attributes
    -------------------------------------------------------------------------

    NULLIF(TRIM(title), '') AS job_title_raw,

    NULLIF(TRIM(company), '') AS company_name_raw,

    NULLIF(TRIM(location), '') AS location_raw,

    CAST(posted_at AS STRING) AS posted_date_raw,

    NULLIF(TRIM(salary), '') AS salary_raw,

    CONCAT(
        COALESCE(descriptions, ''),
        '\n',
        COALESCE(requirements, '')
    ) AS full_text,

    NULLIF(TRIM(tags), '') AS raw_skill_tags,

    CAST(NULL AS STRING) AS company_industry_raw,

    CAST(NULL AS STRING) AS work_mode_raw,

    'vietnamworks' AS source_platform,

    NULLIF(TRIM(url), '') AS source_url,

    -------------------------------------------------------------------------
    -- Metadata
    -------------------------------------------------------------------------

    SAFE.PARSE_DATE(
        '%Y-%m-%d',
        CONCAT(
            year,
            '-',
            LPAD(month, 2, '0'),
            '-',
            LPAD(day, 2, '0')
        )
    ) AS crawl_date,

    CURRENT_TIMESTAMP() AS _loaded_at

FROM source_data

WHERE
    title IS NOT NULL
    AND company IS NOT NULL
    AND url IS NOT NULL