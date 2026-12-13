-- stg_aact__conditions.sql

with

source as (

    select * from {{ source('aact', 'conditions') }}

),

renamed as (

    select

        -- ids
        id                    as condition_id,
        nct_id,

        -- text / categories
        name                  as condition_name,
        downcase_name         as condition_name_lower

    from source

)

select * from renamed