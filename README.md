# jourtempo

<!-- badges: start -->
[![R-CMD-check](https://github.com/jourtempo/jourtempo-r/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/jourtempo/jourtempo-r/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

French electricity tariff calendars in R: the colour of the day under EDF's
**Tempo** tariff (blue, white or red, as announced by RTE), **EJP** and **PP**
peak days, and the history of regulated retail tariffs. Data come from the
free [Jour Tempo API](https://jourtempo.fr/api/#english): no key, no account.

## Installation

```r
install.packages("jourtempo")

# development version
# install.packages("remotes")
remotes::install_github("jourtempo/jourtempo-r")
```

## Today and tomorrow

```r
library(jourtempo)

tempo_today()            # "bleu", "blanc" or "rouge"
tempo_tomorrow()         # same, or "inconnu" until RTE announces it (late morning)
tempo_days_left("red")   # red days still to come this season
ejp_tomorrow()           # TRUE, FALSE, or NA if not published yet / out of season
pp_tomorrow()            # capacity mechanism peak day tomorrow?
```

A Tempo day runs from 6:00 to 6:00, Paris time. Before 6:00, "today" is still
yesterday's colour, as on the bill.

## Daily history since 2014

```r
h <- tempo_history()
head(h)
#>         date colour    season
#> 1 2014-09-01   bleu 2014-2015
#> ...

# red days per season
with(subset(h, colour == "rouge"), table(season))

# which months get the red days
table(months(h$date[h$colour == "rouge"]))
```

`tempo_seasons()` gives one row per season (days of each colour, first and
last red day), `pp_history()` the PP days since 2017 and `trv_history()` the
regulated tariff prices (Base, Heures creuses, Tempo, EJP) since August 2013,
each value with its official source.

```r
trv <- trv_history()
subset(trv, option == "tempo" & puissance_kva == 6 & ht_ttc == "TTC" &
            date_effet == max(date_effet))
```

## Good to know

- Answers are cached in memory until the time the API gives (`perime_apres`):
  the colour changes once a day, there is no point asking more often.
  `jt_clear_cache()` empties the cache.
- If the API cannot be reached, functions return `NULL` with a message instead
  of an error, so a scheduled script does not crash.
- Reusing the data is free, provided you credit the source:
  `jt_attribution()` returns the line to display.

## En français

`jourtempo` donne dans R la couleur Tempo du jour et du lendemain (données RTE),
les jours EJP et PP, les jours restants de la saison, l'historique jour par jour
depuis 2014 et celui des tarifs réglementés depuis 2013, à partir de l'API
gratuite et sans clé de [Jour Tempo](https://jourtempo.fr/api/). Les codes
renvoyés sont ceux de l'API : `"bleu"`, `"blanc"`, `"rouge"`, `"inconnu"`.

Jour Tempo is an independent website, not affiliated with EDF or RTE.
Code licence: MIT.
