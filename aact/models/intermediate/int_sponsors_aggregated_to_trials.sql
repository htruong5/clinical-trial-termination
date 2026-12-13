with

-- source
sponsors as (

    select * from {{ ref('stg_aact__sponsors') }}

),

-- aggregate: one row per trial
aggregated as (

    select
        nct_id,

        -- lead sponsor (exactly one per trial)
        max(sponsor_name)
            filter (where lead_or_collaborator = 'lead')
            as lead_sponsor_name,
        max(agency_class)
            filter (where lead_or_collaborator = 'lead')
            as lead_sponsor_class,

        -- collaborators (zero or more per trial)
        count(*)
            filter (where lead_or_collaborator = 'collaborator')
            as n_collaborators,
        list(distinct agency_class order by agency_class)
            filter (where lead_or_collaborator = 'collaborator')
            as collaborator_classes

    from sponsors
    group by nct_id

)

select * from aggregated