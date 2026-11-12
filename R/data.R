#' NBA player per-game statistics for one regular season
#'
#' Per-game and shooting statistics for NBA players in the 2024-25 regular
#' season, built from ESPN box scores distributed by the hoopR data repository.
#' Players with fewer than 20 games or fewer than 10 minutes per game are
#' excluded. For players who changed teams, statistics combine all of their
#' games and `Team` is the most recent team.
#'
#' @format A data frame with one row per player and these columns:
#' \describe{
#'   \item{Player}{Player name.}
#'   \item{Team}{Team abbreviation (most recent team).}
#'   \item{Pos}{Most common listed position.}
#'   \item{G}{Games played.}
#'   \item{MPG, PPG, RPG, ORB, APG, SPG, BPG, TOV}{Per-game minutes, points,
#'     rebounds, offensive rebounds, assists, steals, blocks and turnovers.}
#'   \item{FG3A}{Three-point attempts per game.}
#'   \item{FG_pct, FG3_pct, FT_pct}{Field goal, three-point and free throw
#'     percentage (0 to 100).}
#'   \item{TS_pct}{True shooting percentage (0 to 100), calculated as points
#'     divided by 2 times (field goal attempts plus 0.44 times free throw
#'     attempts).}
#' }
#' @source ESPN box scores via the hoopR data repository
#'   <https://hoopr.sportsdataverse.org/>. Check the source's terms of use
#'   before redistributing the data.
"nba_players"
