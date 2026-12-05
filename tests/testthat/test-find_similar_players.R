d <- data.frame(
  Player = c("A", "B", "C", "D"),
  PPG = c(10, 11, 30, 10),
  AST = c(1, 2, 9, 1)
)

test_that("the most similar player comes first and the player is excluded", {
  out <- find_similar_players(d, "A", c("PPG", "AST"))
  expect_equal(out$Player, c("D", "B", "C"))
  expect_false("A" %in% out$Player)
  expect_equal(out$distance[1], 0)
})

test_that("n limits the number of rows", {
  expect_equal(nrow(find_similar_players(d, "A", c("PPG", "AST"), n = 2)), 2)
})

test_that("bad inputs give clear errors", {
  expect_error(find_similar_players(d, "Z", c("PPG", "AST")), "exactly one")
  expect_error(find_similar_players(d, "A", c("PPG", "XYZ")), "not found")
})

test_that("n larger than the number of players returns all other players", {
  expect_equal(nrow(find_similar_players(d, "A", c("PPG", "AST"), n = 10)), 3)
})

test_that("players with missing metrics are left out", {
  d2 <- d
  d2$PPG[2] <- NA
  out <- find_similar_players(d2, "A", c("PPG", "AST"))
  expect_false("B" %in% out$Player)
})

test_that("a chosen player with missing metrics gives an error", {
  d2 <- d
  d2$PPG[1] <- NA
  expect_error(find_similar_players(d2, "A", c("PPG", "AST")), "missing values")
})

test_that("non-numeric metrics and a bad n give errors", {
  expect_error(find_similar_players(d, "A", c("Player", "PPG")), "numeric")
  expect_error(find_similar_players(d, "A", c("PPG", "AST"), n = 0), "at least 1")
})
