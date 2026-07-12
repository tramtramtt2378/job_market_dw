{{ config(
    materialized='view'
) }}


WITH base AS (

    SELECT *
    FROM {{ ref('int_salary_parsed') }}

),

cleaned AS (

    SELECT
        *,

        CASE
            WHEN REGEXP_CONTAINS(LOWER(location_raw),
                r'hcm|tp.?hcm|ho chi minh|hồ chí minh|saigon|sài gòn'
            ) THEN 'TP. Hồ Chí Minh'

            WHEN REGEXP_CONTAINS(LOWER(location_raw),
                r'ha noi|hà nội|\bhn\b'
            ) THEN 'Hà Nội'

            WHEN REGEXP_CONTAINS(LOWER(location_raw),
                r'da nang|đà nẵng'
            ) THEN 'Đà Nẵng'

            ELSE 'Other'
        END AS location_clean

    FROM base
)

SELECT

    *,

    CASE
        WHEN location_clean = 'TP. Hồ Chí Minh' THEN 'South'
        WHEN location_clean = 'Hà Nội' THEN 'North'
        WHEN location_clean = 'Đà Nẵng' THEN 'Central'
        ELSE 'Other'
    END AS region

FROM cleaned