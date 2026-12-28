
<!-- README.md is generated from README.Rmd. Please edit that file -->

# tripwire

<!-- badges: start -->

[![R-CMD-check](https://github.com/ampfalaeris/tripwire/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/ampfalaeris/tripwire/actions/workflows/R-CMD-check.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

The goal of tripwire is to provide a simple, lightweight package that
catches bad data before reaching any analysis step(s). It is written in
base R with no imported packages, and it fails loudly: tripwire() stops
(or warns) when a check fails, and every check returns the same
five-column results table.

## Installation

You can install the development version of tripwire from
[GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("ampfalaeris/tripwire")
```

## Example

``` r
library(tripwire)

# Check key columns for missing and duplicated values
check_keys(toy_visits, c("USUBJID", "VISITNUM"))
#>             check             column n_fail  pass            rows
#> 1    keys_missing USUBJID + VISITNUM      5 FALSE 7, 8, 9, 10, 11
#> 2 keys_duplicated USUBJID + VISITNUM      2 FALSE            4, 5

# Check each column for missing values
check_missings(toy_visits)
#>          check   column n_fail  pass      rows
#> 1 data_missing  USUBJID      2 FALSE      7, 9
#> 2 data_missing VISITNUM      3 FALSE 8, 10, 11
#> 3 data_missing   WEIGHT      3 FALSE   3, 6, 9

# Allow up to 30% missing values per column
check_missings(toy_visits, max_prop = 0.3)
#>          check   column n_fail pass      rows
#> 1 data_missing  USUBJID      2 TRUE      7, 9
#> 2 data_missing VISITNUM      3 TRUE 8, 10, 11
#> 3 data_missing   WEIGHT      3 TRUE   3, 6, 9
```

By default, `tripwire()` runs both checks and stops if any fail:

``` r
tripwire(toy_visits,
         keys = c("USUBJID", "VISITNUM"),
         cols = "WEIGHT")
#> Error:
#> ! 3 checks failed: keys_missing (USUBJID + VISITNUM, 5 rows), keys_duplicated (USUBJID + VISITNUM, 2 rows), data_missing (WEIGHT, 3 rows)
```

Set `on_fail = "warn"` to continue, then read the combined results with
`tripwire_results()`:

``` r
tripwire(toy_visits,
         keys = c("USUBJID", "VISITNUM"),
         cols = "WEIGHT",
         on_fail = "warn") |>
  tripwire_results()
#> Warning: 3 checks failed: keys_missing (USUBJID + VISITNUM, 5 rows),
#> keys_duplicated (USUBJID + VISITNUM, 2 rows), data_missing (WEIGHT, 3 rows)
#>             check             column n_fail  pass            rows
#> 1    keys_missing USUBJID + VISITNUM      5 FALSE 7, 8, 9, 10, 11
#> 2 keys_duplicated USUBJID + VISITNUM      2 FALSE            4, 5
#> 3    data_missing             WEIGHT      3 FALSE         3, 6, 9
```

## Related Packages

`pointblank`, `validate`, `assertr`, `diffdf`, and `data.checker`
