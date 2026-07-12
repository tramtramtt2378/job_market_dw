with jobs as (

    select
        job_id,
        job_title_raw,
        company_name_raw,
        location_raw,
        posted_date_raw,
        cast(salary_raw as string) as salary_raw,
        full_text,
        raw_skill_tags,
        company_industry_raw,
        work_mode_raw,
        source_platform,
        source_url,
        crawl_date,
        _loaded_at
    from {{ ref('stg_itviec__jobs') }}

    union all

    select
        job_id,
        job_title_raw,
        company_name_raw,
        location_raw,
        posted_date_raw,
        cast(salary_raw as string) as salary_raw,
        full_text,
        raw_skill_tags,
        company_industry_raw,
        work_mode_raw,
        source_platform,
        source_url,
        crawl_date,
        _loaded_at
    from {{ ref('stg_careerviet__jobs') }}

    union all

    select
        job_id,
        job_title_raw,
        company_name_raw,
        location_raw,
        posted_date_raw,
        cast(salary_raw as string) as salary_raw,
        full_text,
        raw_skill_tags,
        company_industry_raw,
        work_mode_raw,
        source_platform,
        source_url,
        crawl_date,
        _loaded_at
    from {{ ref('stg_vietnamworks__jobs') }}

)

select *
from jobs