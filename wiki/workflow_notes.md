# Workflow Philosophy & Notes

## Why Pipelines?

From the article, three core reasons:

1. **Computation is expensive** — A change midway shouldn't rerun everything.
   Targets caches every output and only reruns what's invalidated.

2. **Projects are iterative** — Domain experts, data scientists, and business
   stakeholders all feed changes back. Targets tracks dependencies so you
   always know what has gone stale.

3. **Clean code / Collaboration** — Breaking code into functions and modular
   targets makes reviewing, debugging, and sharing reproducible.

---

## Drake → Targets Evolution

| Feature | Drake | Targets |
|---------|-------|---------|
| Status | Superseded (2021) | Active |
| Metadata updates | On every check | Only when pipeline runs |
| Dynamic branching | Limited | Full support |
| Parallel efficiency | Good | Improved |
| Data management | Basic | Robust |
| R6 internals | Yes | Yes (cleaner) |

Targets was released in Jan 2021 as the spiritual successor to Drake.
The metadata management improvement is the most impactful change — it lets
you understand exactly which code changes caused which invalidations.

---

## The `_targets/` Cache Folder

When `tar_make()` runs, it creates:

```
_targets/
├── meta/
│   └── meta           # metadata (hashes, timestamps) per target
└── objects/
    ├── df_train       # serialised R object (default: .rds format)
    ├── df_test
    ├── process_data_train
    ├── process_data_test
    ├── xgb_model
    └── predictions
```

- **Never commit `_targets/` to git** — it's git-ignored by default.
- **Do commit `_targets.R`** — that's your reproducibility contract.
- Regenerate the cache any time with `tar_make()`.

---

## Invalidation Logic

Targets uses content hashing (not timestamps) to detect changes.

```
You edit functions.R → load_data() function body changes
    → df_train target: OUTDATED
    → process_data_train: OUTDATED (depends on df_train)
    → xgb_model: OUTDATED
    → predictions: OUTDATED
    → model_report: OUTDATED

    BUT: path_train, path_test, df_test are STILL UP TO DATE
         (they don't depend on load_data())
```

This is the killer feature — `tar_make()` reruns only the chain above,
not the unaffected branches.

---

## renv for Reproducibility

After finalising your package list, initialise renv:

```r
renv::init()       # creates renv.lock + renv/ folder
renv::snapshot()   # record current package versions
```

A colleague can then restore your exact environment with:

```r
renv::restore()    # installs exactly the same package versions
```

Commit `renv.lock` to git. Never commit `renv/library/` (it's large).

---

## Docker Integration

With renv, containerising R code is one extra line:

```dockerfile
FROM rocker/r-ver:4.3.0
WORKDIR /project
COPY renv.lock .
RUN R -e "renv::restore()"   # installs all packages from lock file
COPY . .
CMD ["Rscript", "-e", "targets::tar_make()"]
```

This gives you a fully reproducible pipeline in a container —
no environment drift, no "works on my machine" issues.
