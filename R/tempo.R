#' Tempo colour of today and tomorrow
#'
#' EDF's Tempo tariff gives each day a colour: blue (cheap), white or red
#' (expensive, 22 days a season). RTE, the French transmission system
#' operator, announces tomorrow's colour in the late morning. A Tempo day runs
#' from 6:00 to 6:00 (Paris time): before 6:00, "today" is still yesterday's
#' colour, as on the bill.
#'
#' Codes are the ones used by the API: `"bleu"` (blue), `"blanc"` (white),
#' `"rouge"` (red), and `"inconnu"` when tomorrow is not announced yet.
#'
#' @param refresh If `TRUE`, ignore the in-memory cache.
#' @return `tempo_today()` and `tempo_tomorrow()` return a single colour code.
#'   `tempo()` returns the full answer as a list (season counters, calendar of
#'   the season, source and update times). All return `NULL` with a message if
#'   the API cannot be reached.
#' @seealso [tempo_days_left()], [tempo_history()]
#' @export
#' @examples
#' \donttest{
#' tempo_today()
#' tempo_tomorrow()
#' str(tempo(), max.level = 1)
#' }
tempo <- function(refresh = FALSE) {
  fetch("tempo.json", refresh = refresh)
}

#' @rdname tempo
#' @export
tempo_today <- function(refresh = FALSE) {
  x <- tempo(refresh)
  if (is.null(x)) return(NULL)
  x$aujourdhui$code
}

#' @rdname tempo
#' @export
tempo_tomorrow <- function(refresh = FALSE) {
  x <- tempo(refresh)
  if (is.null(x)) return(NULL)
  x$demain$code
}

#' Tempo days left in the current season
#'
#' A Tempo season runs from 1 September to 31 August with 300 blue, 43 white
#' and 22 red days.
#'
#' @param colour One of `"rouge"` (red), `"blanc"` (white) or `"bleu"` (blue).
#'   English names `"red"`, `"white"` and `"blue"` are accepted too.
#' @param refresh If `TRUE`, ignore the in-memory cache.
#' @return An integer: days of that colour still to come this season, or
#'   `NULL` with a message if the API cannot be reached.
#' @export
#' @examples
#' \donttest{
#' tempo_days_left("red")
#' }
tempo_days_left <- function(colour = c("rouge", "blanc", "bleu", "red", "white", "blue"),
                            refresh = FALSE) {
  colour <- match.arg(colour)
  colour <- switch(colour, red = "rouge", white = "blanc", blue = "bleu", colour)
  x <- tempo(refresh)
  if (is.null(x)) return(NULL)
  as.integer(x$saison$compteurs[[colour]]$restants)
}

#' Tempo colour of every day since September 2014
#'
#' One row per day since 1 September 2014, from RTE's published colours.
#'
#' @param refresh If `TRUE`, ignore the in-memory cache.
#' @return A data frame with columns `date` (Date), `colour` (factor with
#'   levels `bleu`, `blanc`, `rouge`) and `season` (for example
#'   `"2025-2026"`), or `NULL` with a message if the API cannot be reached.
#' @export
#' @examples
#' \donttest{
#' h <- tempo_history()
#' table(h$season, h$colour)
#' }
tempo_history <- function(refresh = FALSE) {
  x <- fetch("tempo-historique.csv", refresh = refresh)
  if (is.null(x)) return(NULL)
  data.frame(
    date = as.Date(x$date),
    colour = factor(x$couleur, levels = c("bleu", "blanc", "rouge")),
    season = x$saison,
    stringsAsFactors = FALSE
  )
}

#' Summary of each Tempo season
#'
#' One row per season since 2014-2015: number of days of each colour, quotas,
#' days left for the current season, and first and last red and white days.
#'
#' @param refresh If `TRUE`, ignore the in-memory cache.
#' @return A data frame (column names as in the API, see
#'   <https://jourtempo.fr/api/#english>), with date columns converted to
#'   `Date`, or `NULL` with a message if the API cannot be reached.
#' @export
#' @examples
#' \donttest{
#' tempo_seasons()[, c("saison", "nb_rouge", "premier_rouge", "dernier_rouge")]
#' }
tempo_seasons <- function(refresh = FALSE) {
  x <- fetch("tempo-saisons.csv", refresh = refresh)
  if (is.null(x)) return(NULL)
  dates <- c("debut", "fin", "dernier_jour_annonce", "premier_rouge",
             "dernier_rouge", "premier_blanc", "dernier_blanc")
  for (d in intersect(dates, names(x))) x[[d]] <- as.Date(x[[d]])
  x
}
