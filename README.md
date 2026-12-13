# Clinical Trial Termination Prediction

Predicts which clinical trials will be terminated, using AACT
(ClinicalTrials.gov) flat files: 615k trials, 8 source tables.

🚧 Work in progress. Stage 1 (data pipeline) complete.

## Stage 1 highlights
- dbt + DuckDB pipeline: staging → intermediate → mart, 27 tests.
- Found and removed several leakage sources: actual enrollment,
  primary completion date, and site counts for withdrawn trials.
- Target: terminated vs completed (~9.4% positive rate).

## Docs
- Setup and pipeline guide: `docs/guides/stage1_pipeline.md`
- Stage plan: `docs/progress.md`
- Key decisions: `docs/decisions/`