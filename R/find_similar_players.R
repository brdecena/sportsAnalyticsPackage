#' Find players with similar statistical profiles
#'
#' Finds the players whose statistics are closest to a chosen player. Each
#' statistic is standardized (mean 0, standard deviation 1) so that no single
#' statistic dominates, and players are ranked by Euclidean distance.
#'
#' @details
#' Players with a missing value in any of the chosen `metrics` are left out.
#' A smaller `distance` means a more similar profile. Statistics are standardized
#' using only the players in `data`, so distances change if you add or remove
#' players. Results also depend on which `metrics` are chosen, so choose
#' statistics that describe the skills you want to compare.
#'
#' @param data A data frame with one row per player.
#' @param player The name of the player to compare against. It must match
#'   exactly one row of `player_col`.
#' @param metrics A character vector naming the numeric columns of `data` used
#'   for the comparison.
#' @param n The number of similar players to return. Defaults to 5.
#' @param player_col The column of `data` that holds player names. Defaults to
#'   `"Player"`.
#'
#' @return A data frame with the player names and a `distance` column, sorted
#'   from most to least similar. The chosen player is not included.
#'
#' @seealso [player_percentiles()]
#'
#' @examples
#' nba <- data.frame(
#'   Player = c("Nikola Jokic", "Luka Doncic", "Jayson Tatum", "LeBron James"),
#'   PPG = c(29.6, 33.9, 27.1, 25.7),
#'   AST = c(10.2, 9.8, 4.9, 8.3)
#' )
#' find_similar_players(nba, "LeBron James", c("PPG", "AST"), n = 2)
#' @export
find_similar_players <- function(data, player, metrics, n = 5,
                                 player_col = "Player") {
  if (!is.data.frame(data)) {
    stop("`data` must be a data frame.", call. = FALSE)
  }
  absent <- setdiff(c(player_col, metrics), names(data))
  if (length(absent) > 0) {
    stop("Columns not found in `data`: ", paste(absent, collapse = ", "),
         call. = FALSE)
  }
  if (!is.numeric(n) || length(n) != 1 || n < 1) {
    stop("`n` must be a single number of at least 1.", call. = FALSE)
  }
  m <- as.matrix(data[, metrics, drop = FALSE])
  if (!is.numeric(m)) {
    stop("All `metrics` must be numeric columns.", call. = FALSE)
  }
  if (sum(data[[player_col]] == player, na.rm = TRUE) != 1) {
    stop("`player` must match exactly one row of `", player_col, "`.",
         call. = FALSE)
  }

  keep <- complete.cases(m)
  d <- data[keep, , drop = FALSE]
  m <- m[keep, , drop = FALSE]
  idx <- which(d[[player_col]] == player)
  if (length(idx) != 1) {
    stop("The chosen player has missing values in `metrics`.", call. = FALSE)
  }

  z <- scale(m)
  z[is.nan(z)] <- 0
  dist <- sqrt(rowSums(sweep(z, 2, z[idx, ], "-")^2))

  out <- data.frame(d[[player_col]], round(dist, 3), stringsAsFactors = FALSE)
  names(out) <- c(player_col, "distance")
  out <- out[-idx, , drop = FALSE]
  out <- out[order(out$distance), , drop = FALSE]
  out <- out[seq_len(min(n, nrow(out))), , drop = FALSE]
  rownames(out) <- NULL
  out
}
