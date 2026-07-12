{{ config(
    materialized='table'
) }}

WITH base AS (

    SELECT DISTINCT
        posted_date
    FROM {{ ref('int_dates_normalized') }}

    WHERE posted_date IS NOT NULL

)

SELECT

    ----------------------------------------------------------------------------
    -- Primary Key (date surrogate key)
    ----------------------------------------------------------------------------
    FORMAT_DATE('%Y%m%d', posted_date) AS date_key,

    ----------------------------------------------------------------------------
    -- Date attribute
    ----------------------------------------------------------------------------
    posted_date AS full_date,

    ----------------------------------------------------------------------------
    -- Time breakdown
    ----------------------------------------------------------------------------
    EXTRACT(YEAR FROM posted_date) AS year,
    EXTRACT(QUARTER FROM posted_date) AS quarter,
    EXTRACT(MONTH FROM posted_date) AS month,
    EXTRACT(WEEK FROM posted_date) AS week,
    EXTRACT(DAY FROM posted_date) AS day,

    ----------------------------------------------------------------------------
    -- Day type
    ----------------------------------------------------------------------------
    CASE
        WHEN EXTRACT(DAYOFWEEK FROM posted_date) IN (1, 7)
        THEN TRUE
        ELSE FALSE
    END AS is_weekend,

    ----------------------------------------------------------------------------
    -- Metadata
    ----------------------------------------------------------------------------
    CURRENT_TIMESTAMP() AS _loaded_at

FROM base