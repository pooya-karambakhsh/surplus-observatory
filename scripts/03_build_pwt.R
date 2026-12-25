# Build the indicator files from the raw PWT workbook. Run from the repo root:
#   Rscript scripts/03_build_pwt.R
suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(readxl)
})
source("scripts/indicators.R")

args <- commandArgs(trailingOnly = TRUE)
raw_path <- if (length(args) > 0) args[1] else "data/raw/pwt110/pwt110.xlsx"
out_dir <- "data/processed"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# guess_max: some columns are empty for the first few thousand rows
raw <- read_excel(raw_path, sheet = "Data", guess_max = 20000)

missing <- setdiff(required_columns, names(raw))
if (length(missing) > 0) stop("Missing columns in ", raw_path, ": ", paste(missing, collapse = ", "))

indicators <- raw |>
  select(all_of(required_columns)) |>
  mutate(year = as.integer(year)) |>
  add_indicators() |>
  flag_flat_labour_share() |>
  arrange(countrycode, year)

write_csv(indicators, file.path(out_dir, "pwt110_indicators.csv"), na = "")

# Smaller file for the web page: rounded, and only rows with a labour share and capital stock
site <- indicators |>
  filter(!is.na(profit_rate_net_cur) | !is.na(profit_rate_net_const)) |>
  select(countrycode, country, year, profit_rate_net_cur, profit_rate_gross_cur,
         profit_rate_net_const, profit_rate_gross_const, profit_share,
         capital_output_ratio_cur, capital_output_ratio_const, labsh_flat) |>
  mutate(across(where(is.double), \(x) round(x, 4)))
write_csv(site, file.path(out_dir, "site_profit_rate.csv"), na = "")

dictionary <- tribble(
  ~column, ~description, ~formula,
  "countrycode", "ISO 3-letter country code", "PWT",
  "country", "Country name", "PWT",
  "year", "Year", "PWT",
  "labsh", "Labour share of GDP, current national prices", "PWT",
  "delta", "Average depreciation rate of the capital stock", "PWT",
  "cgdpo", "Output-side real GDP, current PPPs", "PWT",
  "pl_gdpo", "Price level of cgdpo", "PWT",
  "cn", "Capital stock, current PPPs", "PWT",
  "pl_n", "Price level of the capital stock", "PWT",
  "rgdpna", "Real GDP, constant national prices", "PWT",
  "rnna", "Capital stock, constant national prices", "PWT",
  "profit_share", "Non-labour share of GDP", "1 - labsh",
  "capital_output_ratio_cur", "Capital-output ratio, current prices", "(cn * pl_n) / (cgdpo * pl_gdpo)",
  "profit_rate_gross_cur", "Gross profit rate, current prices", "profit_share / capital_output_ratio_cur",
  "profit_rate_net_cur", "Net profit rate, current prices (headline)", "profit_rate_gross_cur - delta",
  "capital_output_ratio_const", "Capital-output ratio, constant prices", "rnna / rgdpna",
  "profit_rate_gross_const", "Gross profit rate, constant prices", "profit_share / capital_output_ratio_const",
  "profit_rate_net_const", "Net profit rate, constant prices", "profit_rate_gross_const - delta",
  "labsh_flat", "Labour share identical to the year before or after", "see flag_flat_labour_share()"
)
stopifnot(setequal(dictionary$column, names(indicators)))
write_csv(dictionary, file.path(out_dir, "pwt110_indicators_dictionary.csv"))

cat("Rows:", nrow(indicators), "| site rows:", nrow(site),
    "| countries on site:", n_distinct(site$countrycode),
    "| years:", paste(range(site$year), collapse = " to "), "\n")
