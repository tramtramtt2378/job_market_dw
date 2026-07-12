{{ config(
    materialized='view'
) }}

WITH base AS (

    SELECT
        *
    FROM {{ ref('int_role_classified') }}

)

SELECT

    *,

    ----------------------------------------------------------------------------
    -- Salary Minimum (VND)
    ----------------------------------------------------------------------------

    CASE

        ------------------------------------------------------------------------
        -- 15 Tr - 20 Tr VND / 20 - 30 triệu
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(salary_raw),
            r'(\d+)\s*(tr|triệu)?\s*-\s*(\d+)\s*(tr|triệu|vnd)'
        )
        THEN SAFE_CAST(
            REGEXP_EXTRACT(
                LOWER(salary_raw),
                r'^(\d+)'
            ) AS INT64
        ) * 1000000

        ------------------------------------------------------------------------
        -- 15 triệu / 15 Tr
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(salary_raw),
            r'^\d+\s*(tr|triệu)'
        )
        THEN SAFE_CAST(
            REGEXP_EXTRACT(
                LOWER(salary_raw),
                r'(\d+)'
            ) AS INT64
        ) * 1000000

        ------------------------------------------------------------------------
        -- Trên 50 triệu
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(salary_raw),
            r'trên\s*(\d+)'
        )
        THEN SAFE_CAST(
            REGEXP_EXTRACT(
                LOWER(salary_raw),
                r'trên\s*(\d+)'
            ) AS INT64
        ) * 1000000

        ------------------------------------------------------------------------
        -- 550 - 700 USD
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(salary_raw),
            r'(\d+)\s*-\s*(\d+)\s*usd'
        )
        THEN SAFE_CAST(
            REGEXP_EXTRACT(
                LOWER(salary_raw),
                r'^(\d+)'
            ) AS INT64
        ) * 26000

        ------------------------------------------------------------------------
        -- $2,000-3,000 / $1000-$1500
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            salary_raw,
            r'\$'
        )
        THEN SAFE_CAST(
            REPLACE(
                REGEXP_EXTRACT(
                    salary_raw,
                    r'\$\s*([\d,]+)'
                ),
                ',',
                ''
            ) AS INT64
        ) * 26000

        ELSE NULL

    END AS salary_min_vnd,

    ----------------------------------------------------------------------------
    -- Salary Maximum (VND)
    ----------------------------------------------------------------------------

    CASE

        ------------------------------------------------------------------------
        -- 15 Tr - 20 Tr VND / 20 - 30 triệu
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(salary_raw),
            r'(\d+)\s*(tr|triệu)?\s*-\s*(\d+)\s*(tr|triệu|vnd)'
        )
        THEN SAFE_CAST(
            REGEXP_EXTRACT(
                LOWER(salary_raw),
                r'-\s*(\d+)'
            ) AS INT64
        ) * 1000000

        ------------------------------------------------------------------------
        -- 15 triệu / 15 Tr
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(salary_raw),
            r'^\d+\s*(tr|triệu)'
        )
        THEN SAFE_CAST(
            REGEXP_EXTRACT(
                LOWER(salary_raw),
                r'(\d+)'
            ) AS INT64
        ) * 1000000

        ------------------------------------------------------------------------
        -- Up to 40 triệu
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(salary_raw),
            r'up to\s*(\d+)'
        )
        THEN SAFE_CAST(
            REGEXP_EXTRACT(
                LOWER(salary_raw),
                r'up to\s*(\d+)'
            ) AS INT64
        ) * 1000000

        ------------------------------------------------------------------------
        -- 550 - 700 USD
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            LOWER(salary_raw),
            r'(\d+)\s*-\s*(\d+)\s*usd'
        )
        THEN SAFE_CAST(
            REGEXP_EXTRACT(
                LOWER(salary_raw),
                r'-\s*(\d+)'
            ) AS INT64
        ) * 26000

        ------------------------------------------------------------------------
        -- $2,000-3,000 / $1000-$1500
        ------------------------------------------------------------------------
        WHEN REGEXP_CONTAINS(
            salary_raw,
            r'\$'
        )
        THEN SAFE_CAST(
            REPLACE(
                REGEXP_EXTRACT(
                    salary_raw,
                    r'-\s*\$?\s*([\d,]+)'
                ),
                ',',
                ''
            ) AS INT64
        ) * 26000

        ELSE NULL

    END AS salary_max_vnd

FROM base