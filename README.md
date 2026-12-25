# MDH

A static data site of country profit rates, built with Quarto and R from public data.

## Rebuild

Run from the repo root. Needs R with dplyr, readr, readxl, knitr and rmarkdown, plus Quarto.

    Rscript scripts/03_build_pwt.R          # raw workbook to data/processed/
    Rscript scripts/04_check_indicators.R   # formula tests and file checks
    Rscript scripts/05_check_published.R    # reproduces published averages on PWT 10.01
    quarto preview                          # look at it locally
    quarto publish gh-pages                 # publish

## Layout

- `scripts/indicators.R`: every formula. The methods page prints this file.
- `data/raw/`: source files, unchanged. `data/processed/`: built files, committed.
- `index.qmd`, `methods.qmd`, `catalogue.qmd`: the pages.

## Licences

Code: MIT, see `LICENSE`. Data: see `LICENCES.md`. Public data only: no credentials or personal data in this repo.
