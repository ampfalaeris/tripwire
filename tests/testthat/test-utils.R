# --- catch_missings test --------------------------------------
test_that("flags NA, blank, and whitespace values across character, numeric and factor input", {
  v_c <- c("a", "b", NA, "d", "", " ")
  expect_identical(catch_missings(v_c), c(FALSE, FALSE, TRUE, FALSE, TRUE, TRUE))

  v_n <- c(1, 2, 3, NA, 5)
  expect_identical(catch_missings(v_n), c(FALSE, FALSE, FALSE, TRUE, FALSE))

  v_f <- factor(c("x", NA, "y"), exclude = NULL)
  expect_identical(catch_missings(v_f), c(FALSE, TRUE, FALSE))
})

test_that("text 'NA' is not treated as missing", {
  v <- c("a", "b", "NA", NA, "g")
  expect_identical(catch_missings(v), c(FALSE, FALSE, FALSE, TRUE, FALSE))
})
