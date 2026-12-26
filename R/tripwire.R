#' One stop shop to check missing values and missing/duplicated key values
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
#' @param df A data.frame, tibble, or data.table.
#' @param keys Character vector of key column names.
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
#' tripwire(test_df, keys = c("a", "b"))

tripwire <- function(df, keys = NULL, cols = names(df),
         max_prop = 0, on_fail = c("error", "warn")) {
  on_fail <- match.arg(on_fail)
  res_list <- list()
  # check if keys are NULL or given
  if(is.null(keys)) {
    message("No key columns provided. Skipping check_keys.")
  } else {
    res_list[["keys"]] <- check_keys(df, keys = keys)
  }

  res_list[["missings"]] <- check_missings(df, cols = cols, max_prop = max_prop)

  # combine results together
  res <- do.call(rbind, res_list)
  rownames(res) <- NULL

  fails <- res[!res$pass, ]

  if(nrow(fails) > 0) {
    # generate message pieces for failing rows
    pieces <- paste0(fails$check, " (", fails$column,
                     ", ", fails$n_fail, " rows)")

    # step 2: join the pieces into one sentence, with a count up front
    msg <- paste0(nrow(fails), " checks failed: ",
                  paste(pieces, collapse = ", "))

    if(on_fail == "error") {
      stop(msg, call. = FALSE)
    } else {
      warning(msg, call. = FALSE)
    }
  }

  attr(df, "validation") <- res
  invisible(df)
}
