with

-- sources
studies as (

    select * from {{ ref('stg_aact__studies') }}

),

facilities as (

    select * from {{ ref('int_facilities_aggregated_to_trials') }}

),

trial_conditions as (

    select * from {{ ref('int_conditions_aggregated_to_trials') }}

),

interventions as (

    select * from {{ ref('int_interventions_aggregated_to_trials') }}

),

sponsors as (

    select * from {{ ref('int_sponsors_aggregated_to_trials') }}

),

-- join: one row per trial (leakage fields left out)
joined as (

    select
        -- ids and dates
        studies.nct_id,
        studies.study_first_submitted_date,

        -- target
        studies.overall_status,
        case
            when studies.overall_status = 'TERMINATED'
                then 'stopped'
            when studies.overall_status = 'WITHDRAWN'
                then 'withdrawn'
            when studies.overall_status = 'COMPLETED'
                then 'finished'
            when studies.overall_status in (
                'RECRUITING', 'NOT_YET_RECRUITING', 'ACTIVE_NOT_RECRUITING',
                'ENROLLING_BY_INVITATION', 'SUSPENDED'
            )
                then 'running'
            else 'excluded'
        end                                         as status_group,
        case
            when studies.overall_status = 'TERMINATED' then 1
            when studies.overall_status = 'COMPLETED' then 0
        end                                         as is_terminated,

        -- study attributes
        studies.study_type,
        studies.phase,
        studies.number_of_arms,
        studies.has_dmc,
        studies.is_fda_regulated_drug,
        studies.is_fda_regulated_device,

        -- sites
        coalesce(facilities.n_sites, 0)             as n_sites,
        coalesce(facilities.n_countries, 0)         as n_countries,
        facilities.countries,

        -- conditions
        coalesce(trial_conditions.n_conditions, 0)  as n_conditions,
        trial_conditions.condition_names,

        -- interventions
        coalesce(interventions.n_interventions, 0)  as n_interventions,
        interventions.intervention_types,

        -- sponsors
        sponsors.lead_sponsor_name,
        coalesce(sponsors.lead_sponsor_class, 'UNKNOWN')
                                                    as lead_sponsor_class,
        coalesce(sponsors.n_collaborators, 0)       as n_collaborators

    from studies
    left join facilities
        on studies.nct_id = facilities.nct_id
    left join trial_conditions
        on studies.nct_id = trial_conditions.nct_id
    left join interventions
        on studies.nct_id = interventions.nct_id
    left join sponsors
        on studies.nct_id = sponsors.nct_id

),

-- flags: feature decisions live here
flagged as (

    select
        *,
        list_contains(countries, 'United States')   as has_us_site,
        list_contains(intervention_types, 'DRUG')   as is_drug_trial,
        lead_sponsor_class = 'INDUSTRY'             as is_industry_lead,
        regexp_matches(
            array_to_string(condition_names, '|'),
            'cancer|tumou?r|carcinoma|lymphoma|leuk(a)?emia|melanoma'
            || '|sarcoma|neoplasm|myeloma|glioma|blastoma|metasta'
            || '|malignan|mesothelioma|oncolog|hodgkin'
        )                                           as is_oncology,
        regexp_matches(
            array_to_string(condition_names, '|'), '(^|\|)healthy'
        )                                           as is_healthy_volunteer
    from joined

)

select * from flagged