#' Group players into statistical archetypes
#'
#' Groups players with similar statistical profiles using k-means clustering.
#' Each statistic is standardized (mean 0, standard deviation 1) so that no
#' single statistic dominates, then players are assigned to `k` clusters. A
#' cluster is a candidate archetype: look at its average profile (see the
#' `"profile"` attribute) and name it yourself, or supply `labels`.
#'
#' @details
#' Players with a missing value in any of the chosen `metrics` are left out.
#' K-means starts from random centers, so results can change from run to run;
#' set `seed` to get the same groups every time. The function runs k-means
#' from 25 random starts and keeps the best result. Clusters depend on the
#' statistics you choose and on the players in `data`, and k-means does not tell
#' you how many archetypes exist, so compare several values of `k`.
#'
#' @param data A data frame with one row per player.
#' @param metrics A character vector naming the numeric columns of `data` used
#'   to describe each player. At least two are needed.
#' @param k The number of archetypes (clusters). Defaults to 5.
#' @param labels Optional character vector of `k` names for the archetypes, in
#'   cluster order. If `NULL` (the default), archetypes are numbered.
#' @param player_col The column of `data` that holds player names. Defaults to
#'   `"Player"`.
#' @param seed Optional single number used to make the clustering reproducible.
#'   The random number generator is restored afterward.
#'
#' @return A data frame with the player names and an `archetype` column (a
#'   factor), in the same order as `data` with incomplete rows removed. The
#'   `"profile"` attribute is a data frame with one row per archetype, giving
#'   the number of players (`n`) and the average of each metric in its original
#'   units.
#'
#' @seealso [find_similar_players()], [player_percentiles()]
#'
#' @examples
#' nba <- data.frame(
#'   Player = c("A", "B", "C", "D", "E", "F"),
#'   PPG = c(28, 25, 8, 9, 15, 14),
#'   RPG = c(4, 5, 11, 12, 6, 5)
#' )
#' out <- player_archetype(nba, c("PPG", "RPG"), k = 3, seed = 1)
#' out
#' attr(out, "profile")
#' @importFrom stats kmeans complete.cases
#' @export
player_archetype <- function(data, metrics, k = 5, labels = NULL,
                             player_col = "Player", seed = NULL) {
  if (!is.data.frame(data)) {
    stop("`data` must be a data frame.", call. = FALSE)
  }
  if (!is.character(metrics) || length(metrics) < 2) {
    stop("`metrics` must name at least two columns of `data`.", call. = FALSE)
  }
  absent <- setdiff(c(player_col, metrics), names(data))
  if (length(absent) > 0) {
    stop("Columns not found in `data`: ", paste(absent, collapse = ", "),
         call. = FALSE)
  }
  m <- as.matrix(data[, metrics, drop = FALSE])
  if (!is.numeric(m)) {
    stop("All `metrics` must be numeric columns.", call. = FALSE)
  }
  if (!is.numeric(k) || length(k) != 1 || k < 2 || k != round(k)) {
    stop("`k` must be a single whole number of at least 2.", call. = FALSE)
  }
  if (!is.null(labels) && (!is.character(labels) || length(labels) != k)) {
    stop("`labels` must be a character vector of length `k`.", call. = FALSE)
  }
  if (!is.null(seed) && (!is.numeric(seed) || length(seed) != 1)) {
    stop("`seed` must be a single number or NULL.", call. = FALSE)
  }

  keep <- complete.cases(m)
  d <- data[keep, , drop = FALSE]
  m <- m[keep, , drop = FALSE]
  if (nrow(m) <= k) {
    stop("Need more complete players than `k`; found ", nrow(m), ".",
         call. = FALSE)
  }

  z <- scale(m)
  z[is.nan(z)] <- 0

  if (!is.null(seed)) {
    had_seed <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
    if (had_seed) {
      old_seed <- get(".Random.seed", envir = globalenv(), inherits = FALSE)
    }
    on.exit({
      if (had_seed) {
        assign(".Random.seed", old_seed, envir = globalenv())
      } else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
        rm(".Random.seed", envir = globalenv())
      }
    }, add = TRUE)
    set.seed(seed)
  }
  fit <- kmeans(z, centers = k, nstart = 25)

  cl <- fit$cluster
  lev <- if (is.null(labels)) as.character(seq_len(k)) else labels
  out <- data.frame(d[[player_col]], factor(cl, levels = seq_len(k), labels = lev),
                    stringsAsFactors = FALSE)
  names(out) <- c(player_col, "archetype")
  rownames(out) <- NULL

  means <- t(vapply(seq_len(k), function(i) {
    colMeans(m[cl == i, , drop = FALSE])
  }, numeric(ncol(m))))
  colnames(means) <- metrics
  profile <- data.frame(archetype = factor(lev, levels = lev),
                        n = as.integer(tabulate(cl, nbins = k)),
                        round(means, 1), check.names = FALSE)
  rownames(profile) <- NULL
  attr(out, "profile") <- profile
  out
}
