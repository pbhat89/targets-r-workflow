# Targets Command Reference

All key `{targets}` functions used in the article, with usage examples.

---

## Pipeline Inspection

### `tar_glimpse()`
Shows a simple DAG — no metadata, no up-to-date checking. Fast.

```r
tar_glimpse()
# Shows node names + edges only (no colour coding)
# Use this for a quick sanity check of your pipeline structure
```

### `tar_visnetwork()`
Full interactive DAG via `{visNetwork}`. Shows:
- **Blue circles** = targets
- **Triangle nodes** = global functions (from R/ scripts)
- **Colour coding** = green (up-to-date), orange (outdated), grey (unbuilt)

```r
tar_visnetwork()
tar_visnetwork(targets_only = TRUE)   # hide function nodes
tar_visnetwork(label = c("time", "size"))  # show runtime + storage size
```

### `tar_manifest()`
Returns a data frame of every target — name, command, format, pattern, etc.
Good for auditing a complex pipeline.

```r
tar_manifest()
tar_manifest(fields = c("name", "command", "format"))
```

### `tar_outdated()`
Returns names of targets that need to re-run (without actually running them).

```r
tar_outdated()
# character(0)  → everything is up-to-date
# [1] "xgb_model" "predictions"  → these will re-run on tar_make()
```

---

## Pipeline Execution

### `tar_make()`
Runs the pipeline — only executes outdated targets, in correct dependency order.

```r
tar_make()
# Output shows which targets are skipped (up-to-date) and which run
```

### `tar_make_future()` / `tar_make_clustermq()`
Parallel execution variants. Drop-in replacements for `tar_make()`.

```r
library(future)
plan(multisession)
tar_make_future(workers = 4)
```

---

## Accessing Results

### `tar_read()`
Reads a target from the cache and returns its value (doesn't add to environment).

```r
df <- tar_read(process_data_train)
head(df)

preds <- tar_read(predictions)
summary(preds)
```

### `tar_load()`
Loads a target directly into your R environment (like `load()`).

```r
tar_load(xgb_model)
tar_load(predictions)
# Now xgb_model and predictions are in your global environment
```

### `tar_load_everything()`
Loads ALL targets into the environment. Use sparingly on large pipelines.

---

## Cache Management

### `tar_destroy()`
Deletes the `_targets/` cache — forces a full rerun next `tar_make()`.

```r
tar_destroy()
tar_make()   # reruns everything from scratch
```

### `tar_invalidate()`
Marks specific targets as outdated without deleting others.

```r
tar_invalidate(xgb_model)   # only model + downstream will rerun
tar_make()
```

### `tar_prune()`
Deletes targets from the cache that are no longer in `_targets.R`.

```r
tar_prune()   # clean up orphaned cache entries
```

---

## Metadata & Debugging

### `tar_meta()`
Returns metadata for all targets: hash, path, time, size, error messages.

```r
tar_meta()
tar_meta(fields = c("name", "time", "size", "error"))
tar_meta(names = "xgb_model")   # single target
```

### `tar_progress()`
Shows current run status: built, queued, running, cancelled, errored.

```r
tar_progress()
```

### `tar_traceback()`
Shows the error traceback for a failed target.

```r
tar_traceback(xgb_model)
```

---

## tarchetypes Extras

### `tar_render()`
Treats an Rmd file as a target — re-knits only when the Rmd or its inputs change.

```r
tar_render(eda_report, "reports/01_EDA.Rmd", params = list(data = my_data))
```

### `tar_rep()`
Repeat a target multiple times (e.g., multiple simulation runs).

```r
tar_rep(simulation, run_simulation(seed), batches = 10, reps = 5)
```
