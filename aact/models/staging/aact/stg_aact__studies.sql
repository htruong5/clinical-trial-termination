-- stg_aact__studies.sql

with

source as (

    select * from {{ source('aact', 'studies') }}

),

renamed as (

    select

        -- ids
        nct_id,

        -- text / categories
        brief_title,
        official_title,
        acronym,
        study_type,
        overall_status,
        last_known_status,
        phase,
        enrollment_type,
        source                                   as lead_organization_name,
        source_class                             as lead_organization_class,
        why_stopped,

        -- numerics
        try_cast(enrollment as integer)          as enrollment,
        try_cast(number_of_arms as integer)      as number_of_arms,
        try_cast(number_of_groups as integer)    as number_of_groups,

        -- booleans
        try_cast(has_dmc as boolean)                  as has_dmc,
        try_cast(is_fda_regulated_drug as boolean)    as is_fda_regulated_drug,
        try_cast(is_fda_regulated_device as boolean)  as is_fda_regulated_device,
        try_cast(has_expanded_access as boolean)      as has_expanded_access,

        -- dates
        try_cast(study_first_submitted_date as date)  as study_first_submitted_date,
        try_cast(start_date as date)                  as start_date,
        start_date_type,
        try_cast(primary_completion_date as date)     as primary_completion_date,
        primary_completion_date_type,
        try_cast(completion_date as date)             as completion_date,
        completion_date_type,
        try_cast(last_update_posted_date as date)     as last_update_posted_date

    from source

)

select * from renamed