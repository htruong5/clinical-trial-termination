-- stg_aact__calculated_values.sql

with

source as (

    select * from {{ source('aact', 'calculated_values') }}

),

renamed as (

    select

        -- ids
        id                    as calculated_value_id,
        nct_id,

        -- numerics
        try_cast(number_of_facilities as integer)                    as number_of_facilities,
        try_cast(registered_in_calendar_year as integer)             as registered_in_calendar_year,
        try_cast(minimum_age_num as integer)                         as minimum_age_num,
        minimum_age_unit,
        try_cast(maximum_age_num as integer)                         as maximum_age_num,
        maximum_age_unit,
        try_cast(number_of_primary_outcomes_to_measure as integer)   as number_of_primary_outcomes,
        try_cast(number_of_secondary_outcomes_to_measure as integer) as number_of_secondary_outcomes,
        try_cast(number_of_other_outcomes_to_measure as integer)     as number_of_other_outcomes,

        -- booleans
        try_cast(has_us_facility as boolean)       as has_us_facility,
        try_cast(has_single_facility as boolean)   as has_single_facility,

        -- post-outcome fields 
        try_cast(actual_duration as integer)            as actual_duration,
        try_cast(were_results_reported as boolean)      as were_results_reported,
        try_cast(months_to_report_results as integer)   as months_to_report_results,
        try_cast(number_of_sae_subjects as integer)     as number_of_sae_subjects,
        try_cast(number_of_nsae_subjects as integer)    as number_of_nsae_subjects

    from source

)

select * from renamed