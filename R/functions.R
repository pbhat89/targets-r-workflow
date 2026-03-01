# functions.R
# -----------
# All helper functions used in the targets pipeline.
# Each function corresponds to one logical step (A, B, C or D) in the workflow.
# Keeping functions in a separate file means _targets.R stays clean and readable.
#
# Functions here are called by tar_target() in _targets.R.
# Do NOT call tar_make() or library() here — those belong in _targets.R.

library(dplyr)
library(readr)
library(ggplot2)
library(xgboost)
library(caret)


# ── STEP A: Load data ─────────────────────────────────────────────────────────

#' Load a CSV file and return a data frame.
#'
#' @param path Character. Path to the CSV file.
#' @return A tibble / data frame.
load_data <- function(path) {
  message(sprintf("Loading data from: %s", path))
  df <- readr::read_csv(path, show_col_types = FALSE)
  message(sprintf("  Loaded %d rows x %d cols", nrow(df), ncol(df)))
  df
}


# ── STEP B: Pre-process data ──────────────────────────────────────────────────

#' Pre-process the Titanic training dataset.
#'
#' Steps:
#'   1. Select relevant columns
#'   2. Impute missing Age with median
#'   3. Fill missing Embarked with mode
#'   4. Drop Cabin (too many NAs), Name, Ticket, PassengerId
#'   5. One-hot encode Sex and Embarked
#'   6. Drop rows with remaining NAs
#'
#' @param df Data frame returned by load_data().
#' @return Cleaned data frame, ready for modelling.
process_data <- function(df) {
  message("Pre-processing data...")

  df <- df %>%
    # Keep only columns we will use
    dplyr::select(Survived, Pclass, Sex, Age, SibSp, Parch, Fare, Embarked) %>%

    # Impute missing Age with median
    dplyr::mutate(Age = ifelse(is.na(Age), median(Age, na.rm = TRUE), Age)) %>%

    # Fill missing Embarked with the mode (most frequent)
    dplyr::mutate(Embarked = ifelse(
      is.na(Embarked),
      names(which.max(table(Embarked))),
      Embarked
    )) %>%

    # Impute missing Fare with median
    dplyr::mutate(Fare = ifelse(is.na(Fare), median(Fare, na.rm = TRUE), Fare)) %>%

    # One-hot encode Sex: male=1, female=0
    dplyr::mutate(Sex = ifelse(Sex == "male", 1L, 0L)) %>%

    # One-hot encode Embarked
    dplyr::mutate(
      Embarked_Q = ifelse(Embarked == "Q", 1L, 0L),
      Embarked_S = ifelse(Embarked == "S", 1L, 0L)
    ) %>%
    dplyr::select(-Embarked) %>%

    # Drop any remaining NAs
    tidyr::drop_na()

  message(sprintf("  After processing: %d rows x %d cols", nrow(df), ncol(df)))
  df
}

#' Pre-process Titanic test dataset (no Survived column).
#'
#' Same transformations as process_data() but without the Survived column.
#' @param df Data frame returned by load_data() for test set.
#' @return Cleaned data frame for prediction.
process_data_test <- function(df) {
  message("Pre-processing test data...")

  df <- df %>%
    dplyr::select(any_of(c("PassengerId", "Pclass", "Sex", "Age", "SibSp", "Parch", "Fare", "Embarked"))) %>%
    dplyr::mutate(Age  = ifelse(is.na(Age),  median(Age,  na.rm = TRUE), Age)) %>%
    dplyr::mutate(Fare = ifelse(is.na(Fare), median(Fare, na.rm = TRUE), Fare)) %>%
    dplyr::mutate(Embarked = ifelse(is.na(Embarked), "S", Embarked)) %>%
    dplyr::mutate(Sex = ifelse(Sex == "male", 1L, 0L)) %>%
    dplyr::mutate(
      Embarked_Q = ifelse(Embarked == "Q", 1L, 0L),
      Embarked_S = ifelse(Embarked == "S", 1L, 0L)
    ) %>%
    dplyr::select(-Embarked) %>%
    tidyr::drop_na()

  message(sprintf("  Test data processed: %d rows x %d cols", nrow(df), ncol(df)))
  df
}


# ── STEP D support: Model training ───────────────────────────────────────────

#' Train an XGBoost classifier on the processed training data.
#'
#' @param train_df Processed data frame with a 'Survived' column.
#' @param nrounds  Number of boosting rounds.
#' @param eta      Learning rate.
#' @param max_depth Max tree depth.
#' @return A trained xgboost model object.
train_xgb_model <- function(train_df, nrounds = 100, eta = 0.1, max_depth = 4) {
  message("Training XGBoost model...")

  X <- as.matrix(train_df %>% dplyr::select(-Survived))
  y <- train_df$Survived

  dtrain <- xgboost::xgb.DMatrix(data = X, label = y)

  params <- list(
    objective   = "binary:logistic",
    eval_metric = "logloss",
    eta         = eta,
    max_depth   = max_depth,
    subsample   = 0.8
  )

  model <- xgboost::xgb.train(
    params  = params,
    data    = dtrain,
    nrounds = nrounds,
    verbose = 0
  )

  message(sprintf("  Model trained with %d rounds.", nrounds))
  model
}


#' Predict survival on test set and return a data frame of results.
#'
#' @param model   Trained xgboost model from train_xgb_model().
#' @param test_df Processed test data frame.
#' @return Data frame with columns: PassengerId (if present), PredProb, PredLabel.
predict_survival <- function(model, test_df) {
  message("Generating predictions on test set...")

  # Preserve PassengerId for output if present
  id_col <- if ("PassengerId" %in% names(test_df)) test_df$PassengerId else seq_len(nrow(test_df))

  feature_cols <- setdiff(names(test_df), c("PassengerId", "Survived"))
  X_test <- as.matrix(test_df[, feature_cols])

  probs  <- predict(model, X_test)
  labels <- ifelse(probs > 0.5, 1L, 0L)

  results <- data.frame(
    PassengerId = id_col,
    PredProb    = round(probs, 4),
    PredLabel   = labels
  )

  message(sprintf("  Predicted %d rows. Survival rate: %.1f%%",
                  nrow(results), mean(labels) * 100))
  results
}


# ── Helper: bar plot (referenced in the article's tar_visnetwork screenshot) ──

#' Simple bar plot of a categorical column — used in EDA.
#'
#' @param df  Data frame.
#' @param col Column name (unquoted string).
#' @param fill_col Colour for bars.
#' @return A ggplot2 object.
bar_plot <- function(df, col, fill_col = "#2C7BB6") {
  ggplot2::ggplot(df, ggplot2::aes(x = .data[[col]])) +
    ggplot2::geom_bar(fill = fill_col) +
    ggplot2::labs(title = paste("Distribution of", col), x = col, y = "Count") +
    ggplot2::theme_minimal()
}
