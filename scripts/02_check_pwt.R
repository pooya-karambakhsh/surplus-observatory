#!/usr/bin/env Rscript

# Milestone 1: Check PWT 11.0 contents
# Uses only base R and readxl (if available)

dest_file <- "data/raw/pwt110/pwt110.xlsx"

if (!file.exists(dest_file)) {
  stop("File not found: ", dest_file, ". Run 01_fetch_pwt.R first.")
}

# List all sheet names
sheets <- readxl::excel_sheets(dest_file)
cat("Sheet names:\n")
for (s in sheets) {
  cat(" -", s, "\n")
}

# Check if "Data" sheet exists
if (!"Data" %in% sheets) {
  cat("\nWARNING: No sheet named 'Data' found.\n")
  cat("Available sheets:", paste(sheets, collapse = ", "), "\n")
  stop("Cannot proceed without a 'Data' sheet.")
}

# Read the Data sheet
df <- readxl::read_excel(dest_file, sheet = "Data")

# Print column names for debugging
cat("\nColumns in 'Data' sheet:\n")
for (col in names(df)) {
  cat(" -", col, "\n")
}

# Check for required columns
has_countrycode <- "countrycode" %in% names(df)
has_year        <- "year"      %in% names(df)

if (!has_countrycode || !has_year) {
  cat("\nWARNING: Missing required columns.\n")
  if (!has_countrycode) {
    cat("  'countrycode' column not found.\n")
  }
  if (!has_year) {
    cat("  'year' column not found.\n")
  }
  stop("Cannot perform checks without 'countrycode' and/or 'year' columns.")
}

# Compute summary statistics
n_rows       <- nrow(df)
n_countries  <- length(unique(df$countrycode))
min_year     <- min(df$year, na.rm = TRUE)
max_year     <- max(df$year, na.rm = TRUE)

cat("\n--- Summary ---\n")
cat("Row count:          ", n_rows, "\n")
cat("Distinct countrycode:", n_countries, "\n")
cat("Min year:           ", min_year, "\n")
cat("Max year:           ", max_year, "\n")

# Check against expected values
expected_countries <- 185
expected_min_year  <- 1950
expected_max_year  <- 2023

cat("\n--- Mismatches ---\n")
mismatch_count <- 0

if (n_countries != expected_countries) {
  cat("COUNTRY COUNT MISMATCH: got", n_countries, "expected", expected_countries, "\n")
  mismatch_count <- mismatch_count + 1
} else {
  cat("Country count OK:", n_countries, "\n")
}

if (min_year != expected_min_year) {
  cat("MIN YEAR MISMATCH: got", min_year, "expected", expected_min_year, "\n")
  mismatch_count <- mismatch_count + 1
} else {
  cat("Min year OK:", min_year, "\n")
}

if (max_year != expected_max_year) {
  cat("MAX YEAR MISMATCH: got", max_year, "expected", expected_max_year, "\n")
  mismatch_count <- mismatch_count + 1
} else {
  cat("Max year OK:", max_year, "\n")
}

if (mismatch_count == 0) {
  cat("\nAll checks passed: matches expected 185 countries and 1950 to 2023.\n")
} else {
  stop("PWT 11.0 contents are not as expected. Mismatches: ", mismatch_count)
}
