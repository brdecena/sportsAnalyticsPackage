# sportsAnalyticsPackage

> **Status:** early development (version 0.0.0.9000). Three functions are
> available now.

`sportsAnalyticsPackage` helps analysts describe NBA players by their
statistical profiles instead of by traditional positions. It is a final
project for MSDS 457 (Sports Management Analytics) at Northwestern University.

## Who it is for

Basketball analysts, student researchers, and front-office staff who have
per-game or advanced statistics for a set of players and want to compare
players, find look-alikes, and (later) group players into archetypes.

## Installation

```r
# install.packages("remotes")
remotes::install_github("brdecena/sportsAnalyticsPackage")
```

## Expected data

Functions expect a data frame with one row per player, a player-name column
(`Player` by default), and numeric columns for each statistic.

## Basic usage

The package includes `nba_players`, per-game statistics for the 2024-25 NBA
regular season (see `?nba_players`).

```r
library(sportsAnalyticsPackage)

head(nba_players)

# Percentile rank of each player's points per game
nba_players$PPG_pct <- player_percentiles(nba_players, "PPG")

# The five players most similar to the league's top scorer
star <- nba_players$Player[1]
find_similar_players(nba_players, star, c("PPG", "RPG", "APG", "TS_pct"), n = 5)

# Group players into six statistical archetypes
arch <- player_archetype(
  nba_players,
  metrics = c("PPG", "RPG", "APG", "SPG", "BPG", "FG3A", "TS_pct"),
  k = 6, seed = 1
)
head(arch)
attr(arch, "profile")   # average stats and size of each archetype
```

Percentiles, similarity and archetypes are calculated only among the players in
the data you supply. Archetype numbers are arbitrary labels: read the
`"profile"` attribute and name each group yourself, or pass `labels`.

## Functions

| Function | Purpose | Status |
|---|---|---|
| `player_percentiles()` | Percentile rank for a statistic | Available |
| `find_similar_players()` | Players with the closest statistical profiles | Available |
| `compare_players()` | Side-by-side comparison of players | Planned |
| `player_archetype()` | Assign players to statistical archetypes | Available |
| `archetype_summary()` | Describe each archetype | Planned |

## Limitations

- Percentiles always treat a higher value as higher, even for statistics
  where lower is better, such as turnovers.
- Similarity depends on which statistics you choose.
- `nba_players` covers one season (2024-25) and has no advanced statistics
  such as BPM or Win Shares.
- Archetypes come from k-means clustering and are not validated against
  scouting labels; the number of archetypes is your choice.

## Data sources

`nba_players` is built from ESPN box scores distributed by the hoopR data
repository (<https://hoopr.sportsdataverse.org/>). The build script is
`data-raw/nba_players.R`. Check the source's terms of use before redistributing
data.

## Contributing and citation

Bug reports and suggestions are welcome through
[GitHub issues](https://github.com/brdecena/sportsAnalyticsPackage/issues).
To cite this package, use: Decena, Brenden. 2026. *sportsAnalyticsPackage*.
R package, development version. https://github.com/brdecena/sportsAnalyticsPackage.

## License

MIT. See `LICENSE`.
