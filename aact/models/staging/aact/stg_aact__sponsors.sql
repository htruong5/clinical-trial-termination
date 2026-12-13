-- stg_aact__sponsors.sql

with

source as (

    select * from {{ source('aact', 'sponsors') }}

),

renamed as (

    select

        -- ids
        id                    as sponsor_id,
        nct_id,

        -- text / categories
        name                  as sponsor_name,
        agency_class,
        lead_or_collaborator

    from source

)

select * from renamed