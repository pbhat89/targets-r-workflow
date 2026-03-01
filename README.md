# Data Science Workflows with the Targets Package in R

> Companion repository for the Medium article  
> **"Data Science Workflows with the Targets Package in R: End-to-End Example with Code"**  
> by [Prateek Bhatnagar](https://medium.com/data-science/data-science-workflows-with-the-targets-package-in-r-end-to-end-example-with-code-1e31318074c4)

A clean, reproducible, **Make-like pipeline** in R using the `{targets}` package,
applied to an end-to-end Titanic survival prediction workflow.

---

## Why `{targets}`?

> *"Only those parts of the workflow which are interdependent on the updated code should run."*

`{targets}` solves three core problems in data science work:

| Problem | Solution |
|---------|----------|
| Re-running slow code after a small change | Smart caching — only reruns what changed |
| Getting lost in iterative projects | DAG visualisation + dependency tracking |
| Reproducibility for teams | Hash-based cache + renv integration |

The package was released in Jan 2021 as the successor to `{drake}`.

---

## Pipeline Overview

```
data/train.csv ──► load_data ──► process_data_train ──► xgb_model ──► predictions
                                         │                                  │
                                         ▼                                  ▼
                                    eda_report                        model_report
                                    (01_EDA.html)                  (02_model.html)

data/test.csv  ──► load_data ──► process_data_test  ──────────────► predictions
```

### Workflow Steps (A → B → C → D)

| Step | Target | Description |
|------|--------|-------------|
| A | `df_train`, `df_test` | Load Titanic CSVs |
| B | `process_data_train`, `process_data_test` | Impute, encode, clean |
| C | `eda_report` | EDA Rmd → HTML |
| D | `xgb_model`, `predictions`, `model_report` | XGBoost model + diagnostics Rmd → HTML |

---

## Repository Structure

```
targets-r-workflow/
├── _targets.R                   ← MUST be in root; defines the entire pipeline
├── install_packages.R           ← run once to install all dependencies
├── .gitignore
├── R/
│   ├── functions.R              ← all helper functions (load, process, model, plot)
│   └── download_data.R          ← optional: auto-download Titanic data
├── reports/
│   ├── 01_EDA.Rmd               ← EDA notebook (rendered by targets)
│   └── 02_model.Rmd             ← model diagnostics notebook
├── data/
│   ├── README.md                ← how to obtain train.csv / test.csv
│   ├── train.csv                ← add manually (see data/README.md)
│   └── test.csv
├── outputs/                     ← auto-created; predictions.csv saved here
└── wiki/
    ├── workflow_notes.md        ← why pipelines, Drake vs Targets, renv, Docker
    ├── tar_commands_guide.md    ← full command reference with examples
    ├── dag_reading_guide.md     ← how to read tar_visnetwork() DAG colours
    └── graphs/
        └── README.md            ← how to save DAG screenshots
```

---

## Quick Start

### 1. Install packages

```r
source("install_packages.R")
```

### 2. Get the data

```r
source("R/download_data.R")
# or manually place train.csv + test.csv in data/
```

### 3. Preview the pipeline

```r
library(targets)
tar_glimpse()       # quick DAG (no metadata)
tar_visnetwork()    # full interactive DAG — all nodes will show as "outdated"
tar_manifest()      # tabular list of all targets + their commands
```

### 4. Run the pipeline

```r
tar_make()
# Targets runs A → B → C → D in correct order
# Reports saved to: reports/01_EDA.html, reports/02_model.html
# Predictions saved to: outputs/predictions.csv
```

### 5. Inspect results

```r
tar_read(predictions)           # view prediction data frame
tar_load(process_data_train)    # load processed training data into env
tar_read(xgb_model)             # view the trained XGBoost model
```

### 6. Make a change and see smart re-running

```r
# Edit a function in R/functions.R (e.g. change imputation strategy)
tar_visnetwork()    # see which nodes are now outdated (orange)
tar_outdated()      # list the outdated targets
tar_make()          # only reruns the outdated targets — skips the rest
```

---

## Key `{targets}` Commands

```r
tar_glimpse()          # simple DAG preview
tar_visnetwork()       # full interactive DAG with up-to-date status
tar_manifest()         # pipeline audit table
tar_outdated()         # what will rerun?
tar_make()             # execute pipeline
tar_read(target_name)  # read cached result
tar_load(target_name)  # load cached result into environment
tar_destroy()          # clear all cache (full rerun next time)
tar_invalidate(name)   # mark one target outdated
tar_meta()             # metadata: hashes, runtimes, errors
```

See `wiki/tar_commands_guide.md` for the full reference.

---

## The DAG in Action

The `tar_visnetwork()` output gives you an interactive dependency graph.
Here is what the node colours mean:

| Colour | Status | Action on `tar_make()` |
|--------|--------|------------------------|
| 🟢 Green | Up to date | Skipped |
| 🟠 Orange | Outdated | Will rerun |
| ⚫ Grey | Never built | Will build |

![targets DAG concept — nodes showing outdated vs up-to-date status](https://books.ropensci.org/targets/man/figures/tar_visnetwork.png)

> *The image above is from the official targets documentation (ropensci.org).  
> Your own `tar_visnetwork()` will show this graph live in RStudio or your browser.*

See `wiki/dag_reading_guide.md` for detailed reading instructions and example scenarios.

---

## Towards Full Reproducibility

```
{targets}          → smart caching + dependency tracking
    +
{renv}             → exact package version locking (renv.lock)
    +
Docker             → containerised execution (OS + R version fixed)
    =
Fully reproducible pipeline
```

See `wiki/workflow_notes.md` for the renv and Docker setup guides.

---

## References

1. Targets manual: https://books.ropensci.org/targets/
2. Article on R data science workflow: https://towardsdatascience.com/this-is-what-the-ultimate-r-data-analysis-workflow-looks-like-8e7139ee708d
3. renv docs: https://rstudio.github.io/renv/articles/renv.html
4. tarchetypes: https://docs.ropensci.org/tarchetypes/
5. Original article: https://medium.com/data-science/data-science-workflows-with-the-targets-package-in-r-end-to-end-example-with-code-1e31318074c4
