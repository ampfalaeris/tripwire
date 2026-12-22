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

check_keys <- function(df, keys) {
  # make sure keys are a non-empty character vector and df is data frame
  if(any(!is.character(keys)) || length(keys) == 0) {
    stop(
      "Keys must be submitted as a character vector. Please check input."
    )
  }

  if(isFALSE(is.data.frame(df))) {
    stop(
      "Input df value must be a data frame. Please check input."
    )
  }

  # verify no duplicates or missing key values
  if(anyDuplicated(keys) || "" %in% trimws(keys) || anyNA(keys)) {
    stop(
      "Keys contains either duplicated values or empty input values. ",
      "Please check input."
    )
  }

  # check names to make sure keys are column names
  chk_v <- keys %in% colnames(df)

  if(isFALSE(all(chk_v))) {
    stop(
      "Key columns not found in df: ",
      paste(keys[!keys %in% colnames(df)],
            collapse = ", "),
      ". Please check input."
    )
  }
  # start with vector of FALSE values of same length as input df
  vector_na <- rep(FALSE, nrow(df))
  res <- list()
  for(k in keys) {
    tmp_col <- df[[k]]

    # converting to character so an explicit NA factor level counts as missing
    missings <- is.na(as.character(tmp_col))

    vector_na <- vector_na | missings | trimws(tmp_col) %in% ""
    res[[k]] <- tmp_col
  }

  tmp <- as.data.frame(res)
  dupe_check <- duplicated(tmp)

  d <- (dupe_check | duplicated(tmp, fromLast = TRUE)) & !vector_na

  miss_verdict <- sum(vector_na) == 0
  dupe_verdict <- sum(d) == 0

  res_df <- data.frame(
    "check" = c("keys_missing", "keys_duplicated"),
    "column" = paste(keys, collapse = " + "),
    "n_fail" = c(sum(vector_na), sum(d)),
    "pass" = c(miss_verdict, dupe_verdict)
  )

  res_df$rows <- list(which(vector_na), which(d))

  return(res_df)
}
