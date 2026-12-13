with

-- source
facilities as (

    select * from {{ ref('stg_aact__facilities') }}

),

-- aggregate: one row per trial
aggregated as (

    select
        nct_id,
        count(*)                                  as n_sites,
        count(distinct country)                   as n_countries,
        list(distinct country order by country)
            filter (where country is not null)    as countries
    from facilities
    group by nct_id

)

select * from aggregated