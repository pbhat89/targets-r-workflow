# install_packages.R
# ------------------
# Run this ONCE to install all required packages before using the pipeline.
#   source("install_packages.R")
#
# Alternatively, use renv for reproducible package management (see notes.md).

pkgs <- c(
  # Pipeline
  "targets",
  "tarchetypes",   # tar_render() for Rmd targets

  # Data I/O
  "readr",
  "here",

  # Data manipulation
  "dplyr",
  "tidyr",

  # Visualisation
  "ggplot2",
  "scales",

  # Modelling
  "xgboost",
  "caret",

  # Reporting
  "rmarkdown",
  "knitr",

  # DAG visualisation
  "visNetwork",    # required by tar_visnetwork()
  "igraph",

  # Reproducibility (optional but recommended)
  "renv"
)

new_pkgs <- pkgs[!pkgs %in% installed.packages()[, "Package"]]
if (length(new_pkgs) > 0) {
  message(sprintf("Installing %d missing packages: %s",
                  length(new_pkgs), paste(new_pkgs, collapse=", ")))
  install.packages(new_pkgs, repos = "https://cloud.r-project.org")
} else {
  message("All packages already installed.")
}

message("Done. You can now run:  targets::tar_make()")
