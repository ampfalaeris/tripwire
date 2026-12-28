# --- results on the toy data --------------------------------------
test_that("toy data: warn mode warns and names the failed checks", {
  expect_warning(tripwire(toy_visits,
                          keys = c("USUBJID", "VISITNUM"),
                          cols = "WEIGHT",
                          on_fail = "warn"),
                 "checks failed")
})

test_that("toy data: error mode errors and names the failed checks", {
  expect_error(tripwire(toy_visits,
                        keys = c("USUBJID", "VISITNUM"),
                        cols = "WEIGHT",
                        on_fail = "error"),
               "checks failed")
})

# --- clean data passes with no errors -----------------------------
test_that("clean data passes with no errors and expected passing output", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1),
    "c" = c(50, 57, 42)
  )
  expect_silent(tripwire(test_df, keys = c("a", "b"), cols = "c"))
})

test_that("clean data passes with invisible result", {
  test_df <- data.frame(
    "a" = c("005", "005", "006"),
    "b" = c(1, 2, 1),
    "c" = c(50, 57, 42)
  )
  expect_invisible(tripwire(test_df, keys = c("a", "b"), cols = "c"))
})

# --- inputs ----------------------------------------------------
test_that("check_keys is skipped when input is NULL", {
  test_df <- data.frame(
    "a" = c(3, 4, 5),
    "b" = c(1, 2, 7)
  )
  expect_message(tripwire(test_df,
                          keys = NULL,
                          cols = c("a", "b")),
               "No key columns provided. Skipping check_keys.",
               fixed = TRUE)
})

test_that("tripwire_results() holds correct results", {
  expect_warning(res <- tripwire(toy_visits,
                                 keys = c("USUBJID", "VISITNUM"),
                                 cols = "WEIGHT",
                                 on_fail = "warn"),
                 "checks failed")
  expect_equal(tripwire_results(res),
               rbind(check_keys(toy_visits,
                                keys = c("USUBJID", "VISITNUM")),
                     check_missings(toy_visits, "WEIGHT")))
})

test_that("bad on_fail input fails loudly", {
  test_df <- data.frame(
    "a" = c(3, 4, 5),
    "b" = c(1, 2, 7)
  )
  expect_error(tripwire(test_df,
                          keys = NULL,
                          cols = c("a", "b"),
                        on_fail = "fail"),
                 "should be one of",
                 fixed = TRUE)
})

test_that("tripwire() results on plain data fail loudly", {
  expect_error(tripwire_results(toy_visits),
               "No tripwire results found")
})
