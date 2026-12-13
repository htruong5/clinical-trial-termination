# Project Progress

## Stage 1: Data Pipeline
- [x] 1. Connect dbt to DuckDB (created `profiles.yml`, tested with `dbt debug`)
- [x] 2. Set folder defaults (edited `dbt_project.yml`)
- [x] 3. Point dbt at the raw files (created `_aact__sources.yml`)
- [x] 4. Built the first staging model (created `stg_aact__studies.sql`, checked values with `sample_values.py`)
- [x] 5. Built the other 7 staging models (created `stg_aact__*.sql`, built with `dbt run --select staging`)
- [x] 6. Tested the staging models (created `_aact__models.yml`, fixed CSV quoting, passed with `dbt build --select staging`)
- [x] 7. Built 4 intermediate models (created `int_*_aggregated_to_trials.sql` and `_int__models.yml`, passed with `dbt test --select intermediate`)
- [x] 8. Built the trials mart (created `trials.sql` and `trials.yml`, passed with `dbt test --select trials`)
- [x] 9. Built and checked everything (passed `dbt build`, dropped stale views, checked leakage and flags with `dbt show`)

## Stage 2: LLM extraction from eligibility criteria
- [ ] Evaluate against 100 hand labels

## Stage 3: LightGBM model
- [ ] Imbalanced data, time-based split, calibration, SHAP

## Stage 4: Causal question
- [ ] e.g., number of sites → termination, propensity weighting

## Stage 5: Experiment / pilot design
- [ ] Power analysis

## Stage 6: Production
- [ ] pytest, GitHub Actions, MLflow, Docker, drift check

## Stage 7: Dashboard + memo