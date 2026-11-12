# Builds the `nba_players` dataset: one row per player for one NBA regular season.
# Source: ESPN box scores distributed by the hoopR data repository.
# Run from the package root:  source("data-raw/nba_players.R")

library(dplyr)

season <- 2025   # hoopR names a season by the year it ends: 2025 = 2024-25
min_games <- 20  # drop players with very few games
min_mpg <- 10    # drop players with very few minutes per game

box <- hoopR::load_nba_player_box(seasons = season)

mode_chr <- function(x) {
  x <- x[!is.na(x)]
  if (length(x) == 0) return(NA_character_)
  names(sort(table(x), decreasing = TRUE))[1]
}

played <- box %>%
  filter(season_type == 2,                    # regular season only
         !did_not_play,
         !is.na(minutes), as.numeric(minutes) > 0) %>%
  mutate(minutes = as.numeric(minutes))

nba_players <- played %>%
  arrange(game_date) %>%
  group_by(athlete_id) %>%
  summarise(
    Player = last(athlete_display_name),
    Team   = last(team_abbreviation),         # most recent team
    Pos    = mode_chr(athlete_position_abbreviation),
    G      = n(),
    MPG    = mean(minutes),
    PPG    = mean(points),
    RPG    = mean(rebounds),
    ORB    = mean(offensive_rebounds),
    APG    = mean(assists),
    SPG    = mean(steals),
    BPG    = mean(blocks),
    TOV    = mean(turnovers),
    FG3A   = mean(three_point_field_goals_attempted),
    FG_pct  = 100 * sum(field_goals_made) / sum(field_goals_attempted),
    FG3_pct = 100 * sum(three_point_field_goals_made) / sum(three_point_field_goals_attempted),
    FT_pct  = 100 * sum(free_throws_made) / sum(free_throws_attempted),
    TS_pct  = 100 * sum(points) /
              (2 * (sum(field_goals_attempted) + 0.44 * sum(free_throws_attempted))),
    .groups = "drop"
  ) %>%
  filter(G >= min_games, MPG >= min_mpg) %>%
  mutate(across(where(is.numeric), ~ ifelse(is.finite(.x), round(.x, 1), NA_real_))) %>%
  select(-athlete_id) %>%
  arrange(desc(PPG)) %>%
  as.data.frame()

stopifnot(!anyDuplicated(nba_players$Player))   # the package needs unique names

cat("Players kept:", nrow(nba_players), "\n")
print(head(nba_players, 8))
print(colSums(is.na(nba_players)))

usethis::use_data(nba_players, overwrite = TRUE)
