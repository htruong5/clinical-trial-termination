-- stg_aact__facilities.sql

with

source as (

    select * from {{ source('aact', 'facilities') }}

),

renamed as (

    select

        -- ids
        id                    as facility_id,
        nct_id,

        -- text / categories
        name                  as facility_name,
        status                as facility_status,
        city,
        state,
        zip,
        country,

        -- numerics
        try_cast(latitude as double)    as latitude,
        try_cast(longitude as double)   as longitude

    from source

)

select * from renamed