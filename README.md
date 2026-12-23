
<!-- README.md is generated from README.Rmd. Please edit that file -->

# tripwire

<!-- badges: start -->

[![R-CMD-check](https://github.com/ampfalaeris/tripwire/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/ampfalaeris/tripwire/actions/workflows/R-CMD-check.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

The goal of tripwire is to provide a simple, lightweight package that
catches bad data before reaching any analysis step(s). tripwire is a
small package built using base R functions and does not require large
imports/dependencies and fails loudly.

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

check_keys(toy_visits, c("USUBJID", "VISITNUM"))
#>             check             column n_fail  pass            rows
#> 1    keys_missing USUBJID + VISITNUM      5 FALSE 7, 8, 9, 10, 11
#> 2 keys_duplicated USUBJID + VISITNUM      2 FALSE            4, 5
```

## Related Packages

`pointblank`, `validate`, `assertr`, `diffdf`, and `data.checker`
