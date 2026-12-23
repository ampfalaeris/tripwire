# --- results on the toy data --------------------------------------
test_that("toy data: missing and duplicate rows are found", {
  res <- check_keys(toy_visits, c("USUBJID", "VISITNUM"))
  expect_equal(res$rows[[1]], c(7, 8, 9, 10, 11))
  expect_equal(res$rows[[2]], c(4, 5))
})

# --- output shape and types ---------------------------------------
test_that("output shape and types are correct", {
  res <- check_keys(toy_visits, c("USUBJID", "VISITNUM"))
  expect_shape(res, dim = c(2, 5))
  expect_named(res, c("check", "column", "n_fail", "pass", "rows"))
  expect_type(res$n_fail, "integer")
  expect_type(res$rows[[1]], "integer")
  expect_type(res$pass, "logical")
})

# --- input classes -------------------------------------------------
test_that("tibble and data.table input gives the same result as data.frame", {
  skip_if_not_installed("tibble")
  skip_if_not_installed("data.table")

  res <- check_keys(toy_visits, c("USUBJID", "VISITNUM"))
  res_tibble <- check_keys(tibble::as_tibble(toy_visits),
                           c("USUBJID", "VISITNUM"))
  res_dt <- check_keys(data.table::as.data.table(toy_visits),
                       c("USUBJID", "VISITNUM"))
  expect_s3_class(res, "data.frame")
  expect_identical(res_tibble, res)
  expect_identical(res_dt, res)
})

# --- edge cases ----------------------------------------------------
test_that("rows with identical missing keys are not counted as duplicates", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(NA, NA, 1)
    )
  res <- check_keys(test_df, c("a", "b"))

  expect_equal(res$pass, c(FALSE, TRUE))
  expect_equal(res$rows[[1]], c(1, 2))
  expect_equal(res$rows[[2]], integer(0))
  expect_equal(res$n_fail[2], 0)
})

# --- bad inputs ----------------------------------------------------
# still under construction
# test_that("<missing key columns are named in the error>", {
#   expect_error(check_keys(<...>), "<part of the message>")
# })
