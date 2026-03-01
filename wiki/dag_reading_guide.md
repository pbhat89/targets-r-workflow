# How to Read the Targets DAG

When you run `tar_visnetwork()` or `tar_glimpse()`, you get a
Directed Acyclic Graph (DAG). Here's how to interpret it.

---

## Node Types

| Shape | Colour | Meaning |
|-------|--------|---------|
| Circle | Varies | A **target** (output of one pipeline step) |
| Triangle | Varies | A **global function** or object from your `R/` files |
| Diamond | Varies | A **pattern target** (dynamic branching) |

---

## Node Colours

| Colour | Status | Meaning |
|--------|--------|---------|
| Green | Up to date | Output is cached and unchanged — will be SKIPPED by `tar_make()` |
| Orange / Yellow | Outdated | Code or upstream inputs changed — will RERUN |
| Grey | Never built | Not yet in the cache |
| Blue | Running | Currently executing (shown during `tar_make()`) |
| Red | Errored | Failed on last run |

---

## Reading the Flow

Arrows point **downstream** (from dependency → dependent):

```
path_train ──► df_train ──► process_data_train ──► xgb_model ──► predictions
                                                                       │
                                                                       ▼
                                                                 predictions_csv
                                                                       │
path_test  ──► df_test ──► process_data_test ──────────────────► model_report
                                │
                                ▼
                          eda_report
```

**How to use this**: If `process_data_train` is orange, everything to its
right (xgb_model, predictions, predictions_csv, model_report) will also
be orange. `tar_make()` will skip `path_train`, `df_train`, `path_test`,
`df_test` and rerun from `process_data_train` onwards.

---

## Example Scenarios (from the article)

### Scenario 1: Edit `load_data()` function
```
path_train ──► df_train [OUTDATED] ──► process_data_train [OUTDATED] ──► ...all downstream outdated
path_test  ──► df_test  [OUTDATED]
```

### Scenario 2: Edit only `process_data()` (remove `na.omit`)
```
path_train ──► df_train [UP TO DATE]
               └──► process_data_train [OUTDATED] ──► xgb_model [OUTDATED] ──► predictions [OUTDATED]
```
`tar_make()` skips loading data; reruns only processing and downstream.

### Scenario 3: Add a new `eda_report` target
```
process_data_train ──► eda_report [NEW / OUTDATED]  ← only this runs
All other targets still show as UP TO DATE
```

---

## tar_glimpse() vs tar_visnetwork()

| Feature | `tar_glimpse()` | `tar_visnetwork()` |
|---------|-----------------|---------------------|
| Speed | Fast (no metadata) | Slower (reads cache) |
| Up-to-date status | No | Yes (colour coded) |
| Function nodes | No | Yes |
| Interactive | HTML widget | HTML widget |
| Best for | Quick structure check | Full status check before `tar_make()` |
