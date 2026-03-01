# Data

This project uses the **Titanic dataset** (as referenced in the article).

## How to get the data

### Option A — Kaggle (recommended)
1. Go to https://www.kaggle.com/c/titanic/data
2. Download `train.csv` and `test.csv`
3. Place both files in this `data/` folder

### Option B — Auto-download via R script
Run this once in your R console before running the pipeline:

```r
source("R/download_data.R")
```

This will fetch the data from a public mirror and save it here.

### Option C — titanic R package (no download needed)
If you prefer not to use CSV files, set `USE_PACKAGE_DATA = TRUE`
in `_targets.R`. The pipeline will then load from the `titanic` package.

## Files expected

| File | Description |
|------|-------------|
| `train.csv` | 891 rows × 12 cols — labelled (has `Survived` column) |
| `test.csv`  | 418 rows × 11 cols — unlabelled (for prediction) |

## Column Reference

| Column | Description |
|--------|-------------|
| PassengerId | Unique ID |
| Survived | 0 = No, 1 = Yes (only in train) |
| Pclass | Ticket class: 1 = 1st, 2 = 2nd, 3 = 3rd |
| Name | Passenger name |
| Sex | male / female |
| Age | Age in years |
| SibSp | # siblings / spouses aboard |
| Parch | # parents / children aboard |
| Ticket | Ticket number |
| Fare | Passenger fare |
| Cabin | Cabin number |
| Embarked | Port of embarkation: C/Q/S |
