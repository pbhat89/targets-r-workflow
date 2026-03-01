# _targets.R
# ----------
# The targets pipeline definition file.
# This file MUST live in the project root folder.
#
# Pipeline stages (matching the article's A → B → C → D flow):
#   A. Load raw data        (train + test CSVs)
#   B. Pre-process data     (impute, encode, clean)
#   C. EDA report           (Rmd → HTML)
#   D. Model + predictions  (XGBoost, Rmd → HTML with diagnostics)
#
# How to use this file:
#   library(targets)
#   tar_glimpse()          # quick DAG preview (no metadata)
#   tar_visnetwork()       # full DAG with up-to-date / outdated status
#   tar_manifest()         # tabular list of all targets
#   tar_make()             # run the pipeline
#   tar_read(predictions)  # inspect a specific target result

library(targets)
library(tarchetypes)   # for tar_render() — knitting Rmd files as targets

# ── 1. Global options ─────────────────────────────────────────────────────────
# Declare packages needed inside each target (not just the pipeline definition).
tar_option_set(
  packages = c("dplyr", "readr", "ggplot2", "xgboost", "caret", "tidyr")
)

# ── 2. Load all helper functions ──────────────────────────────────────────────
# Sourcing functions.R makes all custom functions available to the pipeline.
# Targets tracks changes to this file — if you edit a function, all downstream
# targets that use it will be automatically invalidated.
source("R/functions.R")

# ── 3. Configuration ──────────────────────────────────────────────────────────
TRAIN_PATH <- "data/train.csv"
TEST_PATH  <- "data/test.csv"

# ── 4. Pipeline definition ────────────────────────────────────────────────────
# Each tar_target() defines one node in the DAG.
# The name= argument is what you use in tar_read() / tar_load().
# Targets ONLY re-runs a step if its inputs (data or code) have changed.

list(

  # ── STEP A: Load raw data ──────────────────────────────────────────────────
  # tar_target with format = "file" tells Targets to track the file hash.
  # If the CSV changes on disk, all downstream targets re-run automatically.
  tar_target(path_train, TRAIN_PATH,    format = "file"),
  tar_target(path_test,  TEST_PATH,     format = "file"),

  tar_target(df_train, load_data(path_train)),
  tar_target(df_test,  load_data(path_test)),

  # ── STEP B: Pre-process data ───────────────────────────────────────────────
  tar_target(process_data_train, process_data(df_train)),
  tar_target(process_data_test,  process_data_test(df_test)),

  # ── STEP C: EDA report (Rmd → HTML) ───────────────────────────────────────
  # tar_render() from tarchetypes treats an Rmd file as a target.
  # It re-renders only when the Rmd file or its input targets change.
  # The params list passes the processed data into the Rmd document.
  tar_render(
    eda_report,
    path   = "reports/01_EDA.Rmd",
    params = list(data = process_data_train)
  ),

  # ── STEP D: Model training ─────────────────────────────────────────────────
  tar_target(xgb_model, train_xgb_model(process_data_train)),

  # Predictions on test set
  tar_target(predictions, predict_survival(xgb_model, process_data_test)),

  # Save predictions to CSV (tracked as a file target)
  tar_target(
    predictions_csv,
    {
      out_path <- "outputs/predictions.csv"
      dir.create("outputs", showWarnings = FALSE)
      readr::write_csv(predictions, out_path)
      out_path   # return path so Targets tracks it as a file
    },
    format = "file"
  ),

  # ── STEP D (cont.): Model diagnostics report (Rmd → HTML) ─────────────────
  tar_render(
    model_report,
    path   = "reports/02_model.Rmd",
    params = list(
      train_data  = process_data_train,
      model       = xgb_model,
      predictions = predictions
    )
  )

)

# ── NOTES ─────────────────────────────────────────────────────────────────────
# To add a new step, just add a new tar_target() to the list above.
# Targets will automatically detect where it fits in the DAG.
#
# Useful commands after editing this file:
#   tar_outdated()      # see which targets need to re-run
#   tar_visnetwork()    # visualise the updated DAG
#   tar_make()          # execute only the outdated targets
#
# To reset and re-run everything from scratch:
#   tar_destroy()       # deletes _targets/ cache
#   tar_make()
