{{ config(materialized='view', schema='staging') }}

-- Source ships numerics as strings with thousand-separator commas ("245,781.45"),
-- so we strip commas before casting. TRY_CAST returns NULL on anything that still
-- won't parse, which lets the model survive dirty inputs instead of failing.

with src as (
    select * from {{ source('sfgov', 'employee_compensation_raw') }}
),

cleaned as (
    select
        year_type,
        try_cast(year as number(4,0)) as year,

        organization_group_code,
        organization_group,
        department_code,
        department,
        union_code,
        union_name,
        job_family_code,
        job_family,
        job_code,
        job,

        -- Pre-2017 rows store numeric IDs here, not names. See publication_era below.
        employee_name as employee_identifier,
        case
            when try_cast(year as number(4,0)) >= 2017 then 'named'
            else 'anonymized'
        end as publication_era,

        try_cast(replace(salaries,       ',', '') as number(18,2)) as salaries,
        try_cast(replace(overtime,       ',', '') as number(18,2)) as overtime,
        try_cast(replace(other_salaries, ',', '') as number(18,2)) as other_salaries,
        try_cast(replace(total_salary,   ',', '') as number(18,2)) as total_salary_source,

        try_cast(replace(retirement,        ',', '') as number(18,2)) as retirement,
        try_cast(replace(health_and_dental, ',', '') as number(18,2)) as health_and_dental,
        try_cast(replace(other_benefits,    ',', '') as number(18,2)) as other_benefits,
        try_cast(replace(total_benefits,    ',', '') as number(18,2)) as total_benefits_source,

        try_cast(replace(total_compensation, ',', '') as number(18,2)) as total_compensation_source,

        try_cast(replace(hours, ',', '') as number(18,2)) as hours,
        employment_type,

        try_cast(data_as_of     as timestamp_ntz) as data_as_of,
        try_cast(data_loaded_at as timestamp_ntz) as data_loaded_at

    from src
)

select * from cleaned