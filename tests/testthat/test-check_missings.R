# --- results on the toy data --------------------------------------
test_that("toy data: missing rows are found", {
  res <- check_missings(toy_visits, "WEIGHT")
  expect_equal(res$rows[[1]], c(3, 6, 9))
})

# --- clean data passes with no errors -----------------------------
test_that("clean data passes with no errors and expected passing output", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  res <- check_missings(test_df, c("a", "b"))
  expect_equal(res$pass, c(TRUE, TRUE))
  expect_equal(res$rows[[1]], integer(0))
  expect_equal(res$rows[[2]], integer(0))
  expect_equal(res$n_fail[1], 0)
  expect_equal(res$n_fail[2], 0)
})

# --- output shape and types ---------------------------------------
test_that("output shape and types are correct", {
  res <- check_missings(toy_visits, c("USUBJID", "VISITNUM", "WEIGHT"))
  expect_shape(res, dim = c(3, 5))
  expect_named(res, c("check", "column", "n_fail", "pass", "rows"))
  expect_type(res$n_fail, "integer")
  expect_type(res$rows[[1]], "integer")
  expect_type(res$pass, "logical")
})

# --- input classes -------------------------------------------------
test_that("tibble and data.table input gives the same result as data.frame", {
  skip_if_not_installed("tibble")
  skip_if_not_installed("data.table")

  res <- check_missings(toy_visits)
  res_tibble <- check_missings(tibble::as_tibble(toy_visits))
  res_dt <- check_missings(data.table::as.data.table(toy_visits))
  expect_s3_class(res, "data.frame")
  expect_identical(res_tibble, res)
  expect_identical(res_dt, res)
})

# --- edge cases ----------------------------------------------------
test_that("max_prop values correctly allow missings within max_prop tolerance", {
  res <- check_missings(toy_visits,
                        c("USUBJID", "VISITNUM", "WEIGHT"),
                        max_prop = 0.2)

  expect_equal(res$pass, c(TRUE, FALSE, FALSE))
  expect_equal(res$rows[[1]], c(7, 9))
  expect_equal(res$rows[[2]], c(8, 10, 11))
  expect_equal(res$rows[[3]], c(3, 6, 9))
  expect_equal(res$n_fail[2], 3)

  res_1l <- check_missings(toy_visits,
                        c("VISITNUM", "WEIGHT"),
                        max_prop = 1L)

  expect_equal(res_1l$pass, c(TRUE, TRUE))
  expect_equal(res_1l$rows[[1]], c(8, 10, 11))
  expect_equal(res_1l$rows[[2]], c(3, 6, 9))
  expect_equal(res_1l$n_fail[2], 3)
})

test_that("zero-row data.frame is handled gracefully without crashing", {
  z_res <- check_missings(toy_visits[0, ], c("USUBJID", "VISITNUM"))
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
  f_res <- check_missings(f_df, "f")
  expect_false(is.na(f_df[["f"]][2]))
  expect_equal(f_res$rows[[1]], 2)
})

# --- bad inputs ----------------------------------------------------
test_that("missing columns are named in the error", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_missings(test_df, c("a", "b", "c")),
               "Columns not found in df: c",
               fixed = TRUE)
})

test_that("blank cols values fire loud error", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_missings(test_df, c("a", "")),
               "Columns contain duplicated or empty input values.",
               fixed = TRUE)
  expect_error(check_missings(test_df, c("a", " ")),
               "Columns contain duplicated or empty input values.",
               fixed = TRUE)
  expect_error(check_missings(test_df, c("a", NA)),
               "Columns contain duplicated or empty input values.",
               fixed = TRUE)
})

test_that("columns provided not as character vector fires correct error", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_missings(test_df, 1),
               "Input column names must be a character vector.",
               fixed = TRUE)
})

test_that("empty cols input fires correct error", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_missings(test_df, character(0)),
               "Input column names must be a character vector.",
               fixed = TRUE)
})

test_that("non data.frame input fires loud error", {
  test_df <- list(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_missings(test_df, c("a", "b")),
               "Input df must be a data frame.",
               fixed = TRUE)
})

test_that("duplicated cols fire the correct error", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1)
  )
  expect_error(check_missings(test_df, c("a", "a")),
               "Columns contain duplicated or empty input values.",
               fixed = TRUE)
})

test_that("improper max_prop input fires loud error", {
  expect_error(check_missings(toy_visits, cols = "WEIGHT", max_prop = -0.1),
               "Max_prop value must be a number between 0 and 1.",
               fixed = TRUE)
  expect_error(check_missings(toy_visits, cols = "WEIGHT", max_prop = NA),
               "Max_prop parameter must be a numeric value, not character or NA.",
               fixed = TRUE)
  expect_error(check_missings(toy_visits, cols = "WEIGHT", max_prop = c(0, 0.5)),
               "Max_prop parameter must be length 1.",
               fixed = TRUE)
  expect_error(check_missings(toy_visits, cols = "WEIGHT", max_prop = NaN),
               "Max_prop parameter must be a numeric value, not character or NA.",
               fixed = TRUE)
  expect_error(check_missings(toy_visits, cols = "WEIGHT", max_prop = "0.2"),
               "Max_prop parameter must be a numeric value, not character or NA.",
               fixed = TRUE)
})

test_that("max_prop boundary test", {
  df <- data.frame(
    "a" = c(1, NA, 3, 4, NA, 6, 7, 8, 9, 10)
  )
  res <- check_missings(df, cols = "a", max_prop = 0.2)
  expect_equal(res$n_fail, 2)
  expect_equal(res$pass, TRUE)
  expect_equal(res$rows[[1]], c(2, 5))
})
