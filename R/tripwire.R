#' One-stop shop to check missing values and missing/duplicated key values
#'
#' This function runs the check_keys() (if keys are given)
#' and the missing check (check_missings()), combines the results,
#' and then errors (default) or warns which columns fail these checks
#' and the number of failures in each.
#'
#' @details
#' See [check_keys()] and [check_missings()] for how each check evaluates rows.
#' @seealso [check_keys()], [check_missings()], [tripwire_results()]
#'
#' @param df A data.frame, tibble, or data.table.
#' @param keys Character vector of key column names (optional).
#' @param cols Character vector of column names.
#' @param max_prop Maximum proportion of missing rows allowed per column,
#' from 0 to 1. Default 0, so any missing value fails.
#' @param on_fail `"error"` (the default) stops when any check fails,
#' `"warn"` warns and returns the data with results attached.
#' @return the input data, returned invisibly, with the results table
#' attached (read it with tripwire_results() directly);
#' with `on_fail` = `"error"`, the function stops instead of
#' returning when any check fails.
#' @export
#' @examples
#' test_df <- data.frame(
#'   "a" = c(NA, rep("001", 2), rep("002", 3), "003", ""),
#'   "b" = c(2, NA, NA, 1, 2, 2, 1, 1),
#'   "c" = c(4, 7, 2, 12, NA, NA, "", 10)
#' )
#' tripwire(test_df, keys = c("a", "b"), on_fail = "warn") |> tripwire_results()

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

    # join the pieces into one sentence, with a count up front
    if(nrow(fails) > 1) {
      msg <- paste0(nrow(fails), " checks failed: ",
                  paste(pieces, collapse = ", "))
    } else {
      msg <- paste0(nrow(fails), " check failed: ",
                    paste(pieces, collapse = ", "))
    }

    if(on_fail == "error") {
      stop(msg, call. = FALSE)
    } else {
      warning(msg, call. = FALSE)
    }
  }

  attr(df, "validation") <- res
  invisible(df)
}

#' Get the results table from a tripwire() run
#'
#' @description This function returns the check results attached by tripwire().
#'
#' @param x data returned by tripwire().
#' @return An n x 5 data.frame (where n is the number of columns
#' checked for missing values) of validation check results, otherwise
#' if keys are provided a (2 + n) x 5 data.frame of check results.
#' The columns report type of check ("check"),
#' column names ("column"), number of failing rows ("n_fail"),
#' pass/fail verdict ("pass"), and a list column of failing rows ("rows").
#' @seealso [tripwire()]
#' @export
#' @examples
#' tripwire(toy_visits, keys = c("USUBJID", "VISITNUM"), on_fail = "warn") |>
#'   tripwire_results()

tripwire_results <- function(x) {
  results <- attr(x, "validation")

  if (is.null(results)) {
    stop("No tripwire results found. Run tripwire() first; ",
         "later transformations may drop the results.",
         call. = FALSE)
  }

  results
}
