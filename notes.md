# Notes & Observations

Personal notes from building the Titanic targets pipeline (companion to the article).

---

## Pipeline Steps Summary

| Step | Target Name | Function | Output |
|------|-------------|----------|--------|
| A | `df_train` / `df_test` | `load_data()` | Raw tibbles |
| B | `process_data_train` / `process_data_test` | `process_data()` | Clean tibbles |
| C | `eda_report` | `tar_render()` | HTML report |
| D | `xgb_model` | `train_xgb_model()` | XGBoost model |
| D | `predictions` | `predict_survival()` | Data frame |
| D | `predictions_csv` | inline write_csv | CSV file |
| D | `model_report` | `tar_render()` | HTML report |

---

## Function Editing Gotchas

- Targets tracks function **body hash**, not just name.
- Changing a comment inside a function does NOT invalidate targets.
- Renaming an argument DOES invalidate all targets that call that function.
- Adding `message()` calls inside a function DOES invalidate (body changed).

To avoid unnecessary invalidations, keep logging outside core functions
or use `invisible()` returns instead of explicit return values.

---

## Rmd Parameters

Passing R objects into Rmd via `params` in `tar_render()` is elegant but has limits:
- Large data frames slow down the Rmd render startup
- Model objects can be very large — consider saving to `rds` and loading inside the Rmd
- Targets serialises params via `saveRDS` before passing to Rmd

---

## Format Options for tar_target()

```r
tar_target(my_data, load_data(), format = "parquet")   # fast columnar storage
tar_target(my_model, train_model(), format = "qs")     # fast serialisation
tar_target(my_file, "data/raw.csv",  format = "file")  # track file by hash
tar_target(my_plot, make_plot(),    format = "file")   # save + track PNG
```

Using `format = "file"` is key for CSVs — it hashes the file content,
not just the path string.

---

## Parallel Execution

```r
# Future backend (multicore on Linux/Mac, multisession on Windows)
library(future)
plan(multisession, workers = 4)
tar_make_future(workers = 4)

# ClusterMQ backend (for HPC / SLURM)
options(clustermq.scheduler = "multicore")
tar_make_clustermq(workers = 4)
```

---

## renv Workflow

```r
renv::init()       # initialise (first time only)
renv::snapshot()   # record versions to renv.lock
renv::restore()    # restore (on a new machine or for a colleague)
renv::status()     # check if env matches lock file
```

Files to commit to git: `renv.lock`
Files to NOT commit: `renv/library/`, `.Rprofile` (project-local only)

---

## Related Packages

| Package | Description |
|---------|-------------|
| `tarchetypes` | Extended targets: tar_render, tar_rep, tar_age, tar_quarto |
| `stantargets` | Stan models as targets |
| `jagstargets` | JAGS models as targets |
| `gittargets` | Git-based data versioning for targets |
| `remake` | Older Make-like workflow (pre-Drake) |
| `luigi` (Python) | Python equivalent — Ruigi is the R port |
| `renv` | Project-local R package management |
| `DVC` | Data version control (Python, but R-compatible) |
