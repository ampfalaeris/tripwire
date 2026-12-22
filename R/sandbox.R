test_df <- data.frame(
  "USUBJID" = c(rep("001", 2), rep("002", 3), "003", "", "004", NA),
  "VISITNUM" = c(1, 2, 1, 2, 2, 1, 1, NA, 2)
)

saveRDS(test_df, file = "toy_data.RDS")

df <- test_df
keys <- c("USUBJID", "VISITNUM")

check_keys <- function(df, keys) {
  # make sure keys are a character vector c() and df is data.frame or data.table
  if(any(!is.character(keys))) {
    stop(
      "Keys must be submitted as a character vector. Please check input."
    )
  }

  # check names to make sure keys are column names
  chk_v <- keys %in% colnames(df)

  if(isTRUE(all(chk_v))) {
    # start with vector of FALSE values of same length as input df
    vector_na <- rep(FALSE, nrow(df))
    res <- list()
    for(k in keys) {
      tmp_df <- df[[k]]
      missings <- is.na(tmp_df)

      vector_na <- vector_na | missings | trimws(tmp_df) == ""
      res[[k]] <- tmp_df
    }

    tmp <- as.data.frame(res)
    dupe_check <- duplicated(tmp)

    d <- dupe_check | duplicated(tmp, fromLast = TRUE) & !vector_na

  } else {
    stop(
      "Missing key values: ", keys[!keys %in% colnames(df)],
      ". Please check input."
      )
  }

  miss_verdict <- ifelse(sum(vector_na) != 0, FALSE, TRUE)
  dupe_verdict <- ifelse(sum(d) != 0, FALSE, TRUE)

  res_df <- data.frame(
    "check" = c("keys_missing", "keys_duplicated"),
    "column" = paste(keys, collapse = " + "),
    "n_fail" = c(sum(vector_na), sum(d)),
    "pass" = c(miss_verdict, dupe_verdict)
  )

  res_df$rows <- c(list(which(vector_na)), list(which(d)))

  return(res_df)
}
