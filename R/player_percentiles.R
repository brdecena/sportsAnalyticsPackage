#' Calculate percentile ranks for a player statistic
#'
#' Converts one numeric statistic (for example points per game) into percentile
#' ranks so that players can be compared on a common 0 to 100 scale.
#'
#' @details
#' Each value is ranked from lowest to highest and the rank is divided by the
#' number of non-missing values, so the highest player always receives 100.
#' Percentiles describe a player's standing among the players in `data` only,
#' not among all NBA players.
#' Tied values receive the average of their ranks. Missing values stay `NA`.
#' A higher percentile always means a higher value, including for statistics
#' where lower is better (for example turnovers), so reverse those statistics
#' before interpreting them as "good".
#'
#' @param data A data frame with one row per player.
#' @param metric A single character string naming a numeric column of `data`.
#'
#' @return A numeric vector the same length as `data`, with values from 0 to 100
#'   rounded to one decimal place.
#'
#' @seealso [find_similar_players()]
#'
#' @examples
#' nba <- data.frame(
#'   Player = c("Nikola Jokic", "Luka Doncic", "Jayson Tatum", "LeBron James"),
#'   PPG = c(29.6, 33.9, 27.1, 25.7)
#' )
#' player_percentiles(nba, "PPG")
#' @export
player_percentiles <- function(data, metric) {
  if (!is.data.frame(data)) {
    stop("`data` must be a data frame.", call. = FALSE)
  }
  if (!is.character(metric) || length(metric) != 1 || !metric %in% names(data)) {
    stop("`metric` must be the name of a single column in `data`.", call. = FALSE)
  }
  x <- data[[metric]]
  if (!is.numeric(x)) {
    stop("`metric` must refer to a numeric column.", call. = FALSE)
  }

  out <- rep(NA_real_, length(x))
  ok <- !is.na(x)
  out[ok] <- round(100 * rank(x[ok], ties.method = "average") / sum(ok), 1)
  out
}
