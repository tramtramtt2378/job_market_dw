{{ config(
    materialized='view'
) }}

WITH source_data AS (

    SELECT
        *
    FROM {{ ref('int_jobs_unified') }}

),

normalized AS (

    SELECT

        *,

        ----------------------------------------------------------------------
        -- Normalize posted_date_raw to DATE
        ----------------------------------------------------------------------

        CASE

            ------------------------------------------------------------------
            -- Format: yyyy-mm-dd
            ------------------------------------------------------------------
            WHEN SAFE.PARSE_DATE('%Y-%m-%d', posted_date_raw) IS NOT NULL
            THEN SAFE.PARSE_DATE('%Y-%m-%d', posted_date_raw)

            ------------------------------------------------------------------
            -- Today
            ------------------------------------------------------------------
            WHEN LOWER(posted_date_raw) = 'today'
            THEN CURRENT_DATE()

            ------------------------------------------------------------------
            -- Yesterday
            ------------------------------------------------------------------
            WHEN LOWER(posted_date_raw) = 'yesterday'
            THEN DATE_SUB(
                CURRENT_DATE(),
                INTERVAL 1 DAY
            )

            ------------------------------------------------------------------
            -- x day ago
            ------------------------------------------------------------------
            WHEN REGEXP_CONTAINS(
                LOWER(posted_date_raw),
                r'^[0-9]+\s+day[s]?\s+ago$'
            )
            THEN DATE_SUB(
                CURRENT_DATE(),
                INTERVAL CAST(
                    REGEXP_EXTRACT(
                        posted_date_raw,
                        r'([0-9]+)'
                    ) AS INT64
                ) DAY
            )

            ------------------------------------------------------------------
            -- x hour ago
            ------------------------------------------------------------------
            WHEN REGEXP_CONTAINS(
                LOWER(posted_date_raw),
                r'^[0-9]+\s+hour[s]?\s+ago$'
            )
            THEN CURRENT_DATE()

            ------------------------------------------------------------------
            -- x minute ago
            ------------------------------------------------------------------
            WHEN REGEXP_CONTAINS(
                LOWER(posted_date_raw),
                r'^[0-9]+\s+minute[s]?\s+ago$'
            )
            THEN CURRENT_DATE()

            ------------------------------------------------------------------
            -- Other formats
            ------------------------------------------------------------------
            ELSE NULL

        END AS posted_date

    FROM source_data

)

SELECT

    * EXCEPT(posted_date),

    --------------------------------------------------------------------------
    -- Data Quality Check
    --------------------------------------------------------------------------

    CASE

        WHEN posted_date > CURRENT_DATE()
        THEN NULL

        WHEN posted_date < DATE '2015-01-01'
        THEN NULL

        ELSE posted_date

    END AS posted_date

FROM normalized