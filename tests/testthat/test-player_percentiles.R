test_that("percentiles use a 0 to 100 scale", {
  d <- data.frame(Player = letters[1:4], PPG = c(10, 20, 30, 40))
  expect_equal(player_percentiles(d, "PPG"), c(25, 50, 75, 100))
})

test_that("ties share the average rank", {
  d <- data.frame(x = c(1, 1, 3))
  expect_equal(player_percentiles(d, "x"), c(50, 50, 100))
})

test_that("missing values stay missing", {
  d <- data.frame(x = c(1, NA, 3))
  expect_equal(player_percentiles(d, "x"), c(50, NA, 100))
})

test_that("bad inputs give clear errors", {
  expect_error(player_percentiles(data.frame(x = 1), "y"), "column")
  expect_error(player_percentiles(data.frame(x = "a"), "x"), "numeric")
  expect_error(player_percentiles(1:3, "x"), "data frame")
})

test_that("a single value ranks 100", {
  expect_equal(player_percentiles(data.frame(x = 5), "x"), 100)
})

test_that("an all-missing column returns all missing", {
  expect_equal(player_percentiles(data.frame(x = c(NA_real_, NA_real_)), "x"),
               c(NA_real_, NA_real_))
})
