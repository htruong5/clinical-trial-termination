# Decision Log

Short notes on key choices. Newest entries at the bottom.

## 2026-12-11

### Use dbt + DuckDB for the pipeline
- DuckDB runs locally with no server; dbt adds modular SQL, tests, and docs.
- Why: lightweight setup.

### Follow the dbt project structure guide
- Layers: staging (views) → intermediate (views) → marts (tables).
- Naming: `stg_[source]__[entity]s`, e.g., `stg_aact__studies`.
- Why: standard, readable structure.

### Keep `profiles.yml` inside the project
- Stored in `aact/` instead of the default `~/.dbt/`.
- Why: anyone cloning the repo can run it without extra setup.

### Organize raw data by source
- Raw files live in `data/raw/aact/`; `data/` is not committed.
- Why: mirrors `models/staging/aact/` and leaves room for future sources.

### Load raw files as text, cast in staging
- Sources use `all_varchar=true`; types are cast in staging models.
- Why: AACT types are inconsistent; casting is staging's job.

### Check real values before choosing types
- Used `scripts/sample_values.py` to inspect each file before writing its model.
- Findings: dates are `YYYY-MM-DD`; booleans are `t`/`f`; categories are uppercase.

### Use `try_cast` instead of `cast`
- Bad values become NULL instead of failing the build.
- Trade-off: can hide problems, so check NULL counts.

### Keep IDs and zip codes as text
- IDs are identifiers, not numbers to calculate with.
- Zip codes can start with 0, which a number would drop.

### Select a subset of `studies` columns
- Kept columns relevant to termination prediction; dropped IPD-sharing, biospecimen, and expanded-access detail fields.
- Kept `*_date_type` columns (ACTUAL vs ESTIMATED) to track what was known when.

### Flag post-outcome fields (leakage risk)
- Kept in staging but must NOT be used as model features:
  - `studies`: `why_stopped`, `completion_date`, `last_update_posted_date`
  - `facilities`: `facility_status`
  - `calculated_values`: `actual_duration`, `were_results_reported`,
    `months_to_report_results`, `number_of_sae_subjects`, `number_of_nsae_subjects`
- Why: these are only known after a trial ends or stops.

### Keep eligibility `criteria` text raw
- `~` is used as a line break, but replacing it could break real uses.
- Cleaning will be decided in a later stage.

### Drop `nlm_download_date` from `calculated_values`
- 0 non-empty values out of 615,615 rows.

### Explicit quote/escape in read_csv
- Problem: DuckDB auto-detected `'` as the quote char; conditions.txt has `|` inside `"..."` fields → column-count errors.
- Fix: set `quote='"', escape='"'` in the source `external_location`.
- Lesson: staging models are views, so source changes need `dbt run`/`dbt build`, not just `dbt test`.

## 2026-12-12

### Add a small intermediate layer
- 4 models roll up many-rows-per-trial tables to one row per trial:
  `int_*_aggregated_to_trials`.
- Naming follows the guide: `int_[entity]s_[verb]s`.
- Why: avoids duplicate rows in the mart and keeps the mart simple.

### Intermediate models only aggregate
- Output: counts + raw lists (e.g. `countries`, `condition_names`).
- Feature flags are defined in the mart.
- Why: keeps judgment calls in one place and easy to change.

### Missing lead sponsor class
- 992 of 615,615 trials have no `agency_class` for the lead sponsor;
  all are WITHHELD status (excluded from training).
- Kept NULL in intermediate (`not_null` test set to warn);
  coalesced to 'UNKNOWN' in the mart. Affects 45 labeled trials.

### Add enrollment and primary completion date to leakage list
- `enrollment`: AACT overwrites planned with actual at trial end.
  Median actual: COMPLETED 66, TERMINATED 20, WITHDRAWN 0.
- `primary_completion_date`: becomes the stop date for stopped trials.
- Future work: recover planned enrollment from historical AACT snapshots.

### Status groups in the mart
- `running`: recruiting, not yet recruiting, active, enrolling, suspended.
- `excluded`: UNKNOWN (status not verified for 2+ years) and
  expanded-access statuses (AVAILABLE, WITHHELD, etc.; not trials).
- All trials kept in the mart; Stage 3 filters to labeled rows.

### Time split anchor = `study_first_submitted_date`
- Known at registration, so safe for a time-based split in Stage 3.
- `start_date_type` not used: likely stays ESTIMATED for trials that
  never start (unverified leakage risk).

### Target = terminated vs completed (withdrawn excluded)
- Withdrawn trials: 34% have 0 sites vs 7% completed, 4% terminated.
- Sites are removed from the registry on withdrawal, so site features
  leak the outcome for withdrawn trials.
- Kept as `status_group = 'withdrawn'`; `is_terminated` is NULL.
- Protects Stage 4 (number of sites → termination).
- Positive rate: ~35k terminated / ~373k labeled (~9.4%).

### Oncology flag = keyword pattern on condition names
- Checked misses with a second keyword list; added blastoma, metasta,
  malignan, mesothelioma, oncolog, hodgkin, British spelling of leukemia.
- Precancerous "intraepithelial neoplasia" intentionally excluded.
- Upgrade path if needed: MeSH terms from AACT `browse_conditions`.