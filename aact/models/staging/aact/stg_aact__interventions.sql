-- stg_aact__interventions.sql

with

source as (

    select * from {{ source('aact', 'interventions') }}

),

renamed as (

    select

        -- ids
        id                    as intervention_id,
        nct_id,

        -- text / categories
        intervention_type,
        name                  as intervention_name,
        description           as intervention_description

    from source

)

select * from renamed