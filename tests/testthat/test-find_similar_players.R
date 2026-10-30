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
