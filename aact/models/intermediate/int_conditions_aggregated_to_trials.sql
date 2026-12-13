with

-- source
conditions as (

    select * from {{ ref('stg_aact__conditions') }}

),

-- aggregate: one row per trial
aggregated as (

    select
        nct_id,
        count(*)                                    as n_conditions,
        list(condition_name_lower
            order by condition_name_lower)          as condition_names
    from conditions
    group by nct_id

)

select * from aggregated