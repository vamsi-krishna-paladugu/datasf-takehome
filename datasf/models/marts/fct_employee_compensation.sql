{{ config(materialized='table', schema='marts') }}

-- total_compensation here is salaries + overtime + other_salaries per the spec,
-- which is narrower than what the source calls "Total Compensation" (that one
-- rolls up benefits too). Keeping both under different names for audit trails.
--
-- tenure_bracket is derived from years observed in the dataset, restricted to
-- named-era rows where the identifier is stable. Not true hire-date tenure --
-- that would need an HR system join.

with stg as (
    select * from {{ ref('stg_employee_compensation') }}
),

tenure as (
    select
        employee_identifier,
        count(distinct year) as years_observed
    from stg
    where publication_era = 'named'
    group by employee_identifier
)

select
    s.year_type,
    s.year,
    s.organization_group_code,
    s.organization_group,
    s.department_code,
    s.department,
    s.union_code,
    s.union_name,
    s.job_family_code,
    s.job_family,
    s.job_code,
    s.job,
    s.employee_identifier,
    s.publication_era,

    s.salaries,
    s.overtime,
    s.other_salaries,
    coalesce(s.salaries, 0) + coalesce(s.overtime, 0) + coalesce(s.other_salaries, 0)
        as total_compensation,

    s.total_salary_source,
    s.total_compensation_source,

    s.retirement,
    s.health_and_dental,
    s.other_benefits,
    s.total_benefits_source,

    s.hours,
    s.employment_type,

    t.years_observed,
    case
        when t.years_observed is null  then 'Unknown (pre-2017 data)'
        when t.years_observed <= 1     then '0-1 years'
        when t.years_observed <= 3     then '2-3 years'
        when t.years_observed <= 5     then '4-5 years'
        when t.years_observed <= 7     then '6-7 years'
        else                                '8+ years'
    end as tenure_bracket,

    s.data_as_of,
    s.data_loaded_at

from stg s
left join tenure t using (employee_identifier)