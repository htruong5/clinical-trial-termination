with

-- source
interventions as (

    select * from {{ ref('stg_aact__interventions') }}

),

-- aggregate: one row per trial
aggregated as (

    select
        nct_id,
        count(*)                                  as n_interventions,
        count(distinct intervention_type)         as n_intervention_types,
        list(distinct intervention_type
            order by intervention_type)           as intervention_types
    from interventions
    group by nct_id

)

select * from aggregated