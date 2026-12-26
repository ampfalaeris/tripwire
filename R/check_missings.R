#' Check columns for missing values
#'
#' This function verifies that all columns contain no missing (`NA` or blank) values.
#' Rows containing missing values are reported per column
#' in a data frame with as many rows as supplied columns,
#' also providing the positions of the failing rows.
#'
#' @details
#' A more detailed breakdown of how rows and columns are evaluated is provided below.
#'
#' * Blanks, whitespace and `NA` factor levels count as missing.
#'   Factors are converted to character so an explicit `NA`
#'   factor level counts as missing.
#'
#' * Rows are reported by position.
#'
#' * A zero-row data.frame returns `pass = TRUE` for all columns.
#'
#' * `Max_prop`: the acceptable proportion of rows missing in each column.
#'   A column passes when its proportion of missing rows is at most `max_prop`.
#'
#' @param df A data.frame, tibble, or data.table
#' @param cols Character vector of column names.
#' @param max_prop Maximum proportion of missing rows allowed per column,
#' from 0 to 1. Default 0, so any missing value fails.
#' @return An nx5 data.frame of validation check results.
#' A data.frame with one row per column in cols.
#' The columns report type of check ("check"),
#' column names ("column"), number of failing rows ("n_fail"),
#' pass/fail verdict ("pass"), and a list column of failing rows ("rows").
#' @export
#' @examples
#' test_df <- data.frame(
#'   "a" = c(NA, rep("001", 2), rep("002", 3), "003", ""),
#'   "b" = c(2, NA, NA, 1, 2, 2, 1, 1),
#'   "c" = c(4, 7, 2, 12, NA, NA, "", 10)
#' )
#' check_missings(test_df, cols = names(test_df))
#' check_missings(test_df, cols = names(test_df), max_prop = 0.3)

check_missings <- function(df, cols = names(df), max_prop = 0) {
  # make sure df is data frame
  if(isFALSE(is.data.frame(df))) {
    stop(
      "Input df must be a data frame. ",
      "Please check input."
    )
  }

  if(isTRUE(!is.character(cols)) || length(cols) == 0) {
    stop(
      "Input column names must be a character vector. ",
      "Please check input."
    )
  }

  # verify no blank or missing column names
  if(anyDuplicated(cols) || "" %in% trimws(cols) || anyNA(cols)) {
    stop(
      "Columns contain duplicated or empty input values. ",
      "Please check input."
    )
  }

  # check names to make sure keys are column names
  chk_v <- cols %in% colnames(df)

  if(isFALSE(all(chk_v))) {
    stop(
      "Columns not found in df: ",
      paste(cols[!cols %in% colnames(df)],
            collapse = ", "),
      ". Please check input."
    )
  }

  if(length(max_prop) != 1) {
    stop(
      "Max_prop parameter must be length 1. ",
      "Please check input."
    )
  }

  if(isTRUE(is.na(max_prop) || !is.numeric(max_prop))) {
    stop(
      "Max_prop parameter must be a numeric value, not character or NA. ",
      "Please check input."
    )
  }

  if(isFALSE(0 <= max_prop && max_prop <= 1)) {
    stop(
      "Max_prop value must be a number between 0 and 1. ",
      "Please check input."
    )
  }

  n_fail <- integer(length(cols))
  rows_out <- vector("list", length(cols))
  pass_fail <- logical(length(cols))

  for (i in seq_along(cols)) {
    tmp_col <- df[[cols[i]]]
    col_length <- length(tmp_col)
    missings <- catch_missings(tmp_col)
    n_fail[i] <- sum(missings)
    chk_zero <- if(col_length == 0) 0 else n_fail[i] / length(tmp_col)
    pass_fail[i] <- chk_zero <= max_prop
    rows_out[[i]] <- which(missings)
  }

  res <- data.frame(
    "check" = "data_missing",
    "column" = cols,
    "n_fail" = n_fail,
    "pass" = pass_fail
  )
  res$rows <- rows_out

  return(res)
}
