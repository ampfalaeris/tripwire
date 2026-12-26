#' Example visit records with planted faults
#'
#' @description A simple made-up data set to show functionality of package
#' functions. Planted faults by row:
#'
#' * Rows 1 - 3, and 6 are clean entries that will pass key checks.
#'
#' * Rows 3, 6, and 9 contain missing `WEIGHT` values.
#'
#' * Rows 4 and 5 contain duplicate key values (`USUBJID` "002", `VISITNUM` 2).
#'
#' * Row 7 contains a blank `USUBJID`.
#'
#' * Row 8 is missing `VISITNUM`.
#'
#' * Row 9 contains a missing `USUBJID`.
#'
#' * Rows 10 and 11 contain identical keys,
#' both missing `VISITNUM` (counted as missing, not duplicated).
#'
#' @format A data frame with 11 rows and 3 variables:
#' * `USUBJID`: character, synthetic subject IDs denoted as 001 - 005.
#' * `VISITNUM`: numeric, synthetic visit number for each subject ID.
#' * `WEIGHT`: numeric, synthetic mouse body weight (grams) at `VISITNUM` per `USUBJID`.
#'
#' @examples
#' check_keys(toy_visits, c("USUBJID", "VISITNUM"))
#' check_missings(toy_visits)
#'
#' @source Synthetic; built by data-raw/toy_visits_data.R.
"toy_visits"
