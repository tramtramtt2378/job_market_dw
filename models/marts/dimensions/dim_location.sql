{{ config(
    materialized='table'
) }}

WITH base AS (

    SELECT DISTINCT
        location_clean
    FROM {{ ref('int_location_normalized') }}

)

SELECT

    ----------------------------------------------------------------------------
    -- surrogate key
    ----------------------------------------------------------------------------
    TO_HEX(MD5(location_clean)) AS location_key,

    ----------------------------------------------------------------------------
    -- business attributes
    ----------------------------------------------------------------------------
    location_clean,

    ----------------------------------------------------------------------------
    -- region (DỰA TRÊN location_clean)
    ----------------------------------------------------------------------------
    CASE

        WHEN location_clean = 'TP. Hồ Chí Minh' THEN 'South'
        WHEN location_clean = 'Hà Nội' THEN 'North'
        WHEN location_clean = 'Đà Nẵng' THEN 'Central'
        WHEN location_clean = 'Remote' THEN 'Remote'
        ELSE 'Other'

    END AS region,

    ----------------------------------------------------------------------------
    -- derived attribute
    ----------------------------------------------------------------------------
    CASE
        WHEN LOWER(location_clean) = 'remote' THEN TRUE
        ELSE FALSE
    END AS is_remote,

    ----------------------------------------------------------------------------
    -- metadata
    ----------------------------------------------------------------------------
    CURRENT_TIMESTAMP() AS _loaded_at

FROM base
WHERE location_clean IS NOT NULL