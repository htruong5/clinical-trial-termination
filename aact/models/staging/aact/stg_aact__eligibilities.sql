-- stg_aact__eligibilities.sql

with

source as (

    select * from {{ source('aact', 'eligibilities') }}

),

renamed as (

    select

        -- ids
        id                    as eligibility_id,
        nct_id,

        -- text / categories
        sampling_method,
        gender,
        gender_description,
        minimum_age           as minimum_age_text,
        maximum_age           as maximum_age_text,
        population,
        criteria              as criteria_text,

        -- booleans
        try_cast(healthy_volunteers as boolean)   as accepts_healthy_volunteers,
        try_cast(gender_based as boolean)         as is_gender_based,
        try_cast(adult as boolean)                as includes_adults,
        try_cast(child as boolean)                as includes_children,
        try_cast(older_adult as boolean)          as includes_older_adults

    from source

)

select * from renamed