toy_visits <- data.frame(
  "USUBJID" = c(rep("001", 2), rep("002", 3), "003", "", "004", NA, rep("005", 2)),
  "VISITNUM" = c(1, 2, 1, 2, 2, 1, 1, NA, 2, NA, NA)
)

usethis::use_data(toy_visits, overwrite = TRUE)
