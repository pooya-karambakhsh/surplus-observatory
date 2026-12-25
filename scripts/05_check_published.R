# Regression test: the headline formula on PWT 10.01 should reproduce published averages.
# Karambakhsh (2024), country averages for 1952 to 2019: China 14%, India 13%.
#   Rscript scripts/05_check_published.R
# Downloads PWT 10.01 once into data/raw/pwt1001/ (gitignored).
suppressPackageStartupMessages({
  library(dplyr)
  library(readxl)
})
source("scripts/indicators.R")

args <- commandArgs(trailingOnly = TRUE)
path <- if (length(args) > 0) args[1] else "data/raw/pwt1001/pwt1001.xlsx"
if (!file.exists(path)) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  options(timeout = 600)
  download.file("https://dataverse.nl/api/access/datafile/354095", path, mode = "wb")
}

expected <- tibble(countrycode = c("CHN", "IND"), published = c(0.14, 0.13))
comparison <- read_excel(path, sheet = "Data", guess_max = 20000) |>
  add_indicators() |>
  filter(countrycode %in% expected$countrycode, between(year, 1952, 2019)) |>
  group_by(countrycode) |>
  summarise(calculated = mean(profit_rate_net_cur, na.rm = TRUE), years = sum(!is.na(profit_rate_net_cur))) |>
  left_join(expected, by = "countrycode") |>
  mutate(match = round(calculated, 2) == published)
print(as.data.frame(comparison))
if (nrow(comparison) != 2 || !all(comparison$match)) stop("Does not reproduce the published averages")
cat("Published averages reproduced\n")
