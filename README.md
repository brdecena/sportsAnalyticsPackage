# sportsAnalyticsPackage

> **Status:** early development (version 0.0.0.9000). Two functions are
> available now; archetype classification is planned.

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

```r
library(sportsAnalyticsPackage)

nba <- data.frame(
  Player = c("Nikola Jokic", "Luka Doncic", "Jayson Tatum", "LeBron James",
             "Stephen Curry", "Victor Wembanyama", "Anthony Edwards",
             "Giannis Antetokounmpo"),
  PPG = c(29.6, 33.9, 27.1, 25.7, 26.4, 24.3, 25.9, 30.4),
  AST = c(10.2, 9.8, 4.9, 8.3, 6.1, 3.7, 5.1, 6.5)
)

# Percentile rank of each player's points per game
player_percentiles(nba, "PPG")
#> [1]  75.0 100.0  62.5  25.0  50.0  12.5  37.5  87.5

# The two players most similar to LeBron James on points and assists
find_similar_players(nba, "LeBron James", c("PPG", "AST"), n = 2)
#>          Player distance
#> 1 Stephen Curry    0.952
#> 2 Anthony Edwards  1.349
```

The values above are illustrative placeholders, not a sourced dataset.
Percentiles and similarity are calculated only among the players in the data
you supply.

## Functions

| Function | Purpose | Status |
|---|---|---|
| `player_percentiles()` | Percentile rank for a statistic | Available |
| `find_similar_players()` | Players with the closest statistical profiles | Available |
| `compare_players()` | Side-by-side comparison of players | Planned |
| `player_archetype()` | Assign players to statistical archetypes | Planned |
| `archetype_summary()` | Describe each archetype | Planned |

## Limitations

- Percentiles always treat a higher value as higher, even for statistics
  where lower is better, such as turnovers.
- Similarity depends on which statistics you choose.
- Data collection and archetype clustering are still in progress.

## Data sources

Planned sources are Basketball Reference (<https://www.basketball-reference.com>)
and the `nbastatR` package (<https://github.com/abresler/nbastatR>). Check each
source's terms of use before redistributing data.

## Contributing and citation

Bug reports and suggestions are welcome through
[GitHub issues](https://github.com/brdecena/sportsAnalyticsPackage/issues).
To cite this package, use: Decena, Brenden. 2026. *sportsAnalyticsPackage*.
R package, development version. https://github.com/brdecena/sportsAnalyticsPackage.

## License

MIT. See `LICENSE`.
