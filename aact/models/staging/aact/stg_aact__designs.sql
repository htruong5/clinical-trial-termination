-- stg_aact__designs.sql

with

source as (

    select * from {{ source('aact', 'designs') }}

),

renamed as (

    select

        -- ids
        id                    as design_id,
        nct_id,

        -- text / categories
        allocation,
        intervention_model,
        intervention_model_description,
        observational_model,
        primary_purpose,
        time_perspective,
        masking,
        masking_description,

        -- booleans
        try_cast(subject_masked as boolean)             as is_subject_masked,
        try_cast(caregiver_masked as boolean)           as is_caregiver_masked,
        try_cast(investigator_masked as boolean)        as is_investigator_masked,
        try_cast(outcomes_assessor_masked as boolean)   as is_outcomes_assessor_masked

    from source

)

select * from renamed