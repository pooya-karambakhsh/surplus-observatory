# Indicator formulas. The methods page prints this file.

required_columns <- c("countrycode", "country", "year", "labsh", "delta",
                      "cgdpo", "pl_gdpo", "cn", "pl_n", "rgdpna", "rnna")

# x / y, but NA (never Inf or NaN) when y is missing or zero
safe_ratio <- function(x, y) dplyr::if_else(is.na(y) | y == 0, NA_real_, x / y)

add_indicators <- function(df) {
  df |>
    dplyr::mutate(
      profit_share = 1 - labsh,

      # Current prices. cgdpo and cn are at PPPs, so each is multiplied by its own
      # price level. Leaving the price levels out can reverse a country's trend.
      capital_output_ratio_cur = safe_ratio(cn * pl_n, cgdpo * pl_gdpo),
      profit_rate_gross_cur    = safe_ratio(profit_share, capital_output_ratio_cur),
      profit_rate_net_cur      = profit_rate_gross_cur - delta,

      # Constant national prices
      capital_output_ratio_const = safe_ratio(rnna, rgdpna),
      profit_rate_gross_const    = safe_ratio(profit_share, capital_output_ratio_const),
      profit_rate_net_const      = profit_rate_gross_const - delta
    )
}

# TRUE when a country's labour share is identical to the year before or after.
# That usually means the value was carried over, not observed.
flag_flat_labour_share <- function(df) {
  df |>
    dplyr::group_by(countrycode) |>
    dplyr::arrange(year, .by_group = TRUE) |>
    dplyr::mutate(
      labsh_flat = dplyr::coalesce(labsh == dplyr::lag(labsh), FALSE) |
                   dplyr::coalesce(labsh == dplyr::lead(labsh), FALSE)
    ) |>
    dplyr::ungroup()
}
