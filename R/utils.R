#' Internal shared helper to assess missing values per vector
#'
#' `NA` (including an explicit `NA` factor level), empty strings, and
#' whitespace-only values are counted as missing.
#'
#' @param column A character, numeric, or factor vector.
#' @return A logical vector the same length as `column`.
#' @noRd

catch_missings <- function(column) {
  char_col <- as.character(column)

  # use %in% rather than ==: NA == "" returns NA, but NA %in% "" returns FALSE,
  # so the result stays strictly TRUE/FALSE
  res <- is.na(char_col) | trimws(char_col) %in% ""

  return(res)
}
