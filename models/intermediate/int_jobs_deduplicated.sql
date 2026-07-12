{{ config(
    materialized='view'
) }}

WITH ranked AS (

    SELECT

        *,

        ROW_NUMBER() OVER (

            PARTITION BY
                job_title_clean,
                company_name_clean,
                posted_date,
                location_clean

            ORDER BY
                crawl_date DESC,
                _loaded_at DESC

        ) AS rn

    FROM {{ ref('int_jobs_filtered_data') }}

)

SELECT

    * EXCEPT(rn)

FROM ranked

WHERE rn = 1