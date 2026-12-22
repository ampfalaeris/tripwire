test_df <- data.frame(
  "USUBJID" = c(rep("001", 2), rep("002", 3), "003", "", "004", NA, rep("005", 2)),
  "VISITNUM" = c(1, 2, 1, 2, 2, 1, 1, NA, 2, NA, NA)
)

saveRDS(test_df, file = "toy_data.RDS")

# set names to this in function call for easy testing
df <- test_df
keys <- c("USUBJID", "VISITNUM")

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
