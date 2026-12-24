#' Check that key columns uniquely identify rows
#'
#' This function verifies that key columns contain no missing (`NA` or blank)
#' or duplicated rows. Missing and duplicate keys are reported separately
#' in a two-row data frame, also providing the positions of the failing rows.
#'
#' @details
#' A more detailed breakdown of how rows and keys are evaluated is provided below.
#'
#' * Blanks, whitespace and `NA` factor levels count as missing.
#'   Factors are converted to character so an explicit `NA`
#'   factor level counts as missing.
#'
#' * Every row of a duplicate group is flagged.
#'   Duplicates are judged on the combination of all key columns,
#'   not on each column separately.
#'
#' * Rows with a missing key are left out of the duplicate check.
#'
#' * Rows are reported by position.
#'
#' * A zero-row data.frame returns `pass = TRUE` for both checks.
#'
#' * Floating-point keys are compared exactly.
#'
#' @param df A data.frame, tibble, or data.table
#' @param keys Character vector of key column names.
#' @return A 2x5 data.frame of validation check results.
#' The first row reports missing key values
#' and the second reports duplicates. The columns report type of check ("check"),
#' key names joined with `" + "` ("column"), number of failing rows ("n_fail"),
#' pass/fail verdict ("pass"), and a list column of failing rows ("rows").
#' @export
#' @examples
#' test_df <- data.frame(
#'   "a" = c(NA, rep("001", 2), rep("002", 3), "003", ""),
#'   "b" = c(2, NA, NA, 1, 2, 2, 1, 1)
#' ) # rows 2 and 3 are identical but both missing a key, so they are not counted as duplicates
#' check_keys(test_df, c("a", "b"))

check_missings <- function() {

}
