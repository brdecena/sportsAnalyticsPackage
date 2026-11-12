make_players <- function() {
  data.frame(
    Player = paste0("P", 1:8),
    PPG = c(28, 27, 26, 25, 6, 7, 5, 8),
    RPG = c(3, 4, 3, 4, 11, 12, 10, 13)
  )
}

test_that("well-separated groups are recovered", {
  out <- player_archetype(make_players(), c("PPG", "RPG"), k = 2, seed = 1)
  expect_equal(nrow(out), 8)
  expect_equal(length(unique(out$archetype[1:4])), 1)
  expect_equal(length(unique(out$archetype[5:8])), 1)
  expect_false(out$archetype[1] == out$archetype[5])
})

test_that("results are reproducible with a seed", {
  a <- player_archetype(make_players(), c("PPG", "RPG"), k = 2, seed = 42)
  b <- player_archetype(make_players(), c("PPG", "RPG"), k = 2, seed = 42)
  expect_equal(a, b)
})

test_that("the profile attribute describes each archetype", {
  out <- player_archetype(make_players(), c("PPG", "RPG"), k = 2, seed = 1)
  prof <- attr(out, "profile")
  expect_equal(nrow(prof), 2)
  expect_equal(sum(prof$n), 8)
  expect_true(all(c("PPG", "RPG") %in% names(prof)))
})

test_that("labels name the archetypes", {
  out <- player_archetype(make_players(), c("PPG", "RPG"), k = 2,
                          labels = c("Scorer", "Big"), seed = 1)
  expect_true(all(out$archetype %in% c("Scorer", "Big")))
})

test_that("players with missing values are left out", {
  d <- make_players()
  d$PPG[1] <- NA
  out <- player_archetype(d, c("PPG", "RPG"), k = 2, seed = 1)
  expect_equal(nrow(out), 7)
  expect_false("P1" %in% out$Player)
})

test_that("the global random seed is restored", {
  set.seed(7)
  before <- runif(1)
  set.seed(7)
  invisible(player_archetype(make_players(), c("PPG", "RPG"), k = 2, seed = 99))
  expect_equal(runif(1), before)
})

test_that("bad input gives clear errors", {
  d <- make_players()
  expect_error(player_archetype(1:5, c("PPG", "RPG")), "data frame")
  expect_error(player_archetype(d, "PPG"), "at least two")
  expect_error(player_archetype(d, c("PPG", "nope")), "not found")
  expect_error(player_archetype(d, c("PPG", "RPG"), k = 1), "at least 2")
  expect_error(player_archetype(d, c("PPG", "RPG"), k = 8), "more complete")
  expect_error(player_archetype(d, c("PPG", "RPG"), k = 2, labels = "x"), "length")
  d$Player <- as.character(d$Player)
  d$PPG <- as.character(d$PPG)
  expect_error(player_archetype(d, c("PPG", "RPG")), "numeric")
})
