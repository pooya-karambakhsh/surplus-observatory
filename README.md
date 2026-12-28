# Surplus Observatory

Open data for political economy: a static site of country profit rates, built with Quarto and R from public data.

## Rebuild

Run from the repo root. Requires R with dplyr, readr, readxl, knitr and rmarkdown, plus Quarto.

    Rscript scripts/03_build_pwt.R          # raw workbook to data/processed/
    Rscript scripts/04_check_indicators.R   # formula tests and file checks
    Rscript scripts/05_check_published.R    # reproduces published averages on PWT 10.01
    quarto preview                          # look at it locally
    quarto publish gh-pages                 # publish

## Layout

- `scripts/indicators.R`: every formula. The methods page prints this file.
- `data/raw/`: source files, unchanged. `data/processed/`: built files, committed.
- `index.qmd`, `methods.qmd`, `catalogue.qmd`, `about.qmd`: the pages.

## Contributing

Open an issue for mistakes and suggestions, or send a pull request. New datasets need a licence that allows them to be republished.

## Licences

Code: MIT, see `LICENSE`. Site text: CC BY 4.0. Data: see `LICENCES.md`. Public data only: no credentials or personal data in this repo.
