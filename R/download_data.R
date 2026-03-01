# download_data.R
# ---------------
# Fetches the Titanic train/test CSVs from a public GitHub mirror.
# Run once before executing the pipeline:
#   source("R/download_data.R")

TRAIN_URL <- "https://raw.githubusercontent.com/datasciencedojo/datasets/master/titanic.csv"

DATA_DIR <- here::here("data")
dir.create(DATA_DIR, showWarnings = FALSE)

# Download combined Titanic CSV and split into train/test
message("Downloading Titanic data...")

titanic_raw <- readr::read_csv(TRAIN_URL, show_col_types = FALSE)

# Split: use first 891 rows as "train" (labelled), rest as test
train_data <- titanic_raw[1:min(891, nrow(titanic_raw)), ]
test_data  <- titanic_raw[, !names(titanic_raw) %in% "Survived"]  # strip label for test

readr::write_csv(train_data, file.path(DATA_DIR, "train.csv"))
readr::write_csv(test_data,  file.path(DATA_DIR, "test.csv"))

message("Done. Files saved to data/train.csv and data/test.csv")
