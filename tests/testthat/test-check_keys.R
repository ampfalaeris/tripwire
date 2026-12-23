# --- results on the toy data --------------------------------------
test_that("toy data: missing and duplicate rows are found", {
  res <- check_keys(toy_visits, c("USUBJID", "VISITNUM"))
  expect_equal(res$rows[[1]], c(7, 8, 9, 10, 11))
  expect_equal(res$rows[[2]], c(4, 5))
})

# --- clean data passes with no errors -----------------------------
test_that("clean data passes with no errors and expected passing output", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  res <- check_keys(test_df, c("a", "b"))
  expect_equal(res$pass, c(TRUE, TRUE))
  expect_equal(res$rows[[1]], integer(0))
  expect_equal(res$rows[[2]], integer(0))
  expect_equal(res$n_fail[1], 0)
  expect_equal(res$n_fail[2], 0)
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

test_that("whitespace-only values result as missing values, not duplicates", {
  tmp_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(" ", " ", " ")
  )
  res <- check_keys(tmp_df, c("a", "b"))
  expect_equal(res$pass, c(FALSE, TRUE))
  expect_equal(res$rows[[1]], c(1, 2, 3))
  expect_equal(res$rows[[2]], integer(0))
})

test_that("zero-row data.frame is handled gracefully without crashing", {
  z_res <- check_keys(toy_visits[0, ], c("USUBJID", "VISITNUM"))
  expect_equal(z_res$n_fail, c(0, 0))
  expect_equal(z_res$pass, c(TRUE, TRUE))
  expect_equal(z_res$rows[[1]], integer(0))
  expect_equal(z_res$rows[[2]], integer(0))
  expect_shape(z_res, dim = c(2, 5))
})

test_that("explicit NA factor level is counted as missing", {
  f_df <- data.frame(
    "f" = factor(c("x", NA, "y"), exclude = NULL),
    "b" = c(1, 1, 1)
  )
  f_res <- check_keys(f_df, "f")
  expect_false(is.na(f_df[["f"]][2]))
  expect_equal(f_res$rows[[1]], 2)
})

test_that("floating-point keys are compared exactly", {
  tmp_df <- data.frame(
    "a" = c("002", "002", "003", "003"),
    "b" = c(0.1 + 0.2, 0.3, 0.5, 0.5)
  )
  res <- check_keys(tmp_df, c("a", "b"))
  expect_false(0.1 + 0.2 == 0.3)
  expect_equal(res$rows[[2]], c(3, 4))
})

# --- bad inputs ----------------------------------------------------
test_that("missing key columns are named in the error", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_keys(test_df, c("a", "b", "c")),
               "Key columns not found in df: c",
               fixed = TRUE)
})

test_that("blank key values fire loud error", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_keys(test_df, c("a", "")),
               "Keys contains either duplicated values or empty input values.",
               fixed = TRUE)
  expect_error(check_keys(test_df, c("a", " ")),
               "Keys contains either duplicated values or empty input values.",
               fixed = TRUE)
  expect_error(check_keys(test_df, c("a", NA)),
               "Keys contains either duplicated values or empty input values.",
               fixed = TRUE)
})

test_that("key columns provided not as character vector fires correct error", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_keys(test_df, 1),
               "Keys must be submitted as a character vector.",
               fixed = TRUE)
})

test_that("empty key input fires correct error", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_keys(test_df, character(0)),
               "Keys must be submitted as a character vector.",
               fixed = TRUE)
})

test_that("non data.frame input fires loud error", {
  test_df <- list(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_keys(test_df, c("a", "b")),
               "Input df value must be a data frame.", fixed = TRUE)
})

test_that("duplicated keys fire the correct error", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_keys(test_df, c("a", "a")),
               "Keys contains either duplicated values or empty input values.",
               fixed = TRUE)
})

