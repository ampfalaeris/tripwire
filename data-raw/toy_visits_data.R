toy_visits <- data.frame(
  "USUBJID" = c(rep("001", 2), rep("002", 3), "003", "", "004", NA, rep("005", 2)),
  "VISITNUM" = c(1, 2, 1, 2, 2, 1, 1, NA, 2, NA, NA),
  "WEIGHT" = c(28, 35, NA, 18, 22, NA, 35, 32, NA, 29, 38)
)

usethis::use_data(toy_visits, overwrite = TRUE)
