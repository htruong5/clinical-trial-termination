# Data Pipeline (Stage 1)

## Layers
Follows the [dbt project structure guide](https://docs.getdbt.com/best-practices/how-we-structure/1-guide-overview).

| Layer | Purpose | Built as |
|---|---|---|
| `staging` | Clean each raw file: rename, cast types | views |
| `intermediate` | Roll up many-rows-per-trial tables to one row per trial | views |
| `marts` | Final analysis table: one row per trial, with the target label | tables |

`dbt build` runs 13 models and 27 tests (1 expected warning: missing lead sponsor class).

## Project structure
```
clinical-trial-termination/
├── aact/                      # dbt project
│   └── models/
│       ├── staging/aact/      # one view per raw AACT file
│       ├── intermediate/      # roll-ups to one row per trial
│       └── marts/             # trials table (one row per trial)
├── data/
│   ├── raw/aact/              # AACT .txt files (pipe-delimited, not committed)
│   └── aact.duckdb            # DuckDB database built by dbt (not committed)
├── docs/                      # pipeline guide, progress, decisions
├── scripts/                   # helper Python scripts
└── requirements.txt           # pinned Python packages
```

## Setup (Windows, PowerShell)
```powershell
# 1. Create and activate a virtual environment
python -m venv .venv
.\.venv\Scripts\Activate.ps1

# If activation is blocked, run once:
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned

# 2. Install dependencies
pip install -r requirements.txt
dbt --version
```

## Data
1. Download the AACT flat-files zip from https://aact.ctti-clinicaltrials.org/
2. Extract these files into `data/raw/aact/`:
   `studies`, `sponsors`, `interventions`, `facilities`,
   `eligibilities`, `designs`, `conditions`, `calculated_values` (all `.txt`)

## dbt commands
Run these from inside the `aact/` folder:
```powershell
cd aact
dbt debug                              # check connection to DuckDB
dbt parse                              # check project files for errors
dbt build                              # run all models + tests
dbt build --select staging             # run + test one layer
dbt run --select stg_aact__studies     # build one model
dbt test --select intermediate         # test one layer
dbt show --select stg_aact__studies --limit 5   # preview rows
dbt show --inline "select ..." --limit 20       # ad-hoc query
```

## Staging models

| Model | Grain | Notes |
|---|---|---|
| `stg_aact__studies` | one row per trial | Contains target (`overall_status`) |
| `stg_aact__sponsors` | one row per sponsor per trial | Lead + collaborators |
| `stg_aact__interventions` | one row per intervention per trial | |
| `stg_aact__facilities` | one row per site per trial | `facility_status` is post-outcome |
| `stg_aact__eligibilities` | one row per trial | `criteria_text` used in Stage 2 |
| `stg_aact__designs` | one row per trial | Randomization, masking |
| `stg_aact__conditions` | one row per condition per trial | |
| `stg_aact__calculated_values` | one row per trial | Has post-outcome fields |

## Intermediate models

All are one row per trial (`int_*_aggregated_to_trials`).

| Model | Columns |
|---|---|
| `int_facilities_aggregated_to_trials` | `n_sites`, `n_countries`, `countries` |
| `int_conditions_aggregated_to_trials` | `n_conditions`, `condition_names` |
| `int_interventions_aggregated_to_trials` | `n_interventions`, `n_intervention_types`, `intervention_types` |
| `int_sponsors_aggregated_to_trials` | `lead_sponsor_name`, `lead_sponsor_class`, `n_collaborators`, `collaborator_classes` |

## Marts

### `trials`
One row per trial (615,615 rows). Leakage fields are excluded.

**Target**

| Column | Values |
|---|---|
| `status_group` | `stopped` (terminated), `withdrawn`, `finished` (completed), `running`, `excluded` |
| `is_terminated` | 1 = terminated, 0 = completed, NULL = no label |

Withdrawn trials have no label because their sites are removed from the
registry, which leaks the outcome (see `docs/decisions.md`).

**Columns**

| Group | Columns |
|---|---|
| IDs and dates | `nct_id`, `study_first_submitted_date` (time split anchor) |
| Study attributes | `study_type`, `phase`, `number_of_arms`, `has_dmc`, `is_fda_regulated_drug`, `is_fda_regulated_device` |
| Sites | `n_sites`, `n_countries`, `countries` |
| Conditions | `n_conditions`, `condition_names` |
| Interventions | `n_interventions`, `intervention_types` |
| Sponsors | `lead_sponsor_name`, `lead_sponsor_class`, `n_collaborators` |
| Flags | `has_us_site`, `is_drug_trial`, `is_industry_lead`, `is_oncology`, `is_healthy_volunteer` |

Not yet joined: `designs`, `eligibilities` (Stage 2), `calculated_values`.

## Helper scripts
Run from the project root:
```powershell
# List the column names of a raw AACT file
python scripts\list_columns.py studies

# Show example values for each column
python scripts\sample_values.py studies

```