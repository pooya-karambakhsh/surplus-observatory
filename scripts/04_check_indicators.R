# Check the formulas and the built files. Stops on the first failure.
#   Rscript scripts/04_check_indicators.R
suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
})
source("scripts/indicators.R")
near_to <- function(x, y, tol = 1e-6) isTRUE(all(abs(x - y) < tol))

# 1. Formulas on made-up numbers with answers worked out by hand
made_up <- tibble(
  countrycode = "XXX", country = "Test", year = 2000:2002,
  labsh = c(0.6, 0.6, 0.5), delta = 0.04,
  cgdpo = 100, pl_gdpo = 0.5, cn = c(300, 0, 300), pl_n = 0.8,   # 50 output, 240 capital
  rgdpna = 100, rnna = c(300, 0, 300)
)
result <- made_up |> add_indicators() |> flag_flat_labour_share()
stopifnot(
  "current-price gross rate: 0.4 * 50 / 240" = near_to(result$profit_rate_gross_cur[1], 0.0833333),
  "current-price net rate" = near_to(result$profit_rate_net_cur[1], 0.0433333),
  "constant-price gross rate: 0.4 * 100 / 300" = near_to(result$profit_rate_gross_const[1], 0.1333333),
  "constant-price net rate" = near_to(result$profit_rate_net_const[1], 0.0933333),
  "zero capital gives NA, not Inf" =
    is.na(result$profit_rate_net_cur[2]) && is.na(result$profit_rate_net_const[2]),
  "flat labour share flag" = identical(result$labsh_flat, c(TRUE, TRUE, FALSE))
)
cat("Formula tests passed\n")

# 2. The built file
built <- read_csv("data/processed/pwt110_indicators.csv", show_col_types = FALSE, guess_max = 20000)
values <- built |> select(starts_with("profit_"), starts_with("capital_"))
stopifnot(
  "required columns present" = all(required_columns %in% names(built)),
  "one row per country and year" = !anyDuplicated(built[c("countrycode", "year")]),
  "no Inf or NaN" = !any(sapply(values, \(x) any(is.infinite(x) | is.nan(x)))),
  "headline identity holds" = near_to(
    with(filter(built, !is.na(profit_rate_net_cur)),
         (1 - labsh) * cgdpo * pl_gdpo / (cn * pl_n) - delta - profit_rate_net_cur), 0)
)
cat("File checks passed\n\n")

# 3. Report only
cat("Missing values per indicator\n")
print(sapply(values, \(x) sum(is.na(x))))
cat("\nNet profit rate (current prices) outside 0 to 0.5:",
    sum(built$profit_rate_net_cur < 0 | built$profit_rate_net_cur > 0.5, na.rm = TRUE), "rows\n")
cat("Labour share flat in", round(100 * mean(built$labsh_flat[!is.na(built$labsh)])), "% of rows that have one\n\n")
built |>
  filter(countrycode %in% c("AUS", "CHN", "DEU", "USA"), year %in% c(1960, 1990, max(year))) |>
  select(countrycode, year, profit_rate_net_cur, profit_rate_net_const, profit_share, capital_output_ratio_cur) |>
  mutate(across(where(is.double) & !year, \(x) round(x, 3))) |>
  as.data.frame() |>
  print()
