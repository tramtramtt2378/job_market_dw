{{ config(
    materialized='view'
) }}

WITH base AS (

    SELECT
        *
    FROM {{ ref('int_location_normalized') }}

)

SELECT

    *,

    ----------------------------------------------------------------------------
    -- Company Name Standardization
    ----------------------------------------------------------------------------

    CASE

        ------------------------------------------------------------------------
        -- Missing Company Name
        ------------------------------------------------------------------------
        WHEN company_name_raw IS NULL
            OR TRIM(company_name_raw) = ''
        THEN 'Unknown Company'

        ------------------------------------------------------------------------
        -- Normalize Company Name
        ------------------------------------------------------------------------
        ELSE

            NULLIF(

                TRIM(

                    REGEXP_REPLACE(

                        REGEXP_REPLACE(

                            REGEXP_REPLACE(

                                LOWER(company_name_raw),

                                ----------------------------------------------------------------
                                -- Remove company prefix
                                ----------------------------------------------------------------
                                r'^(công ty|cong ty)\s+',
                                ''

                            ),

                            ----------------------------------------------------------------
                            -- Remove legal suffix
                            ----------------------------------------------------------------
                            r'\b(tnhh|jsc|co\.?,?\s*ltd|ltd|limited|corp\.?|corporation|inc\.?)\b',
                            ''

                        ),

                        ----------------------------------------------------------------
                        -- Normalize multiple spaces
                        ----------------------------------------------------------------
                        r'\s+',
                        ' '

                    )

                ),

                ''

            )

    END AS company_name_clean

FROM base