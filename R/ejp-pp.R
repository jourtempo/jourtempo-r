#' EJP days
#'
#' EJP ("Effacement Jours de Pointe") is an older EDF tariff with 22 peak days
#' between 1 November and 31 March, announced the day before.
#'
#' @param refresh If `TRUE`, ignore the in-memory cache.
#' @return `ejp_today()` and `ejp_tomorrow()` return `TRUE` (EJP day),
#'   `FALSE` (normal day) or `NA` (not published yet, or out of season).
#'   `ejp()` returns the full answer as a list. All return `NULL` with a
#'   message if the API cannot be reached.
#' @export
#' @examples
#' \donttest{
#' ejp_tomorrow()
#' ejp()$saison$restants
#' }
ejp <- function(refresh = FALSE) {
  fetch("ejp.json", refresh = refresh)
}

#' @rdname ejp
#' @export
ejp_today <- function(refresh = FALSE) {
  x <- ejp(refresh)
  if (is.null(x)) return(NULL)
  as_flag(x$aujourdhui$ejp)
}

#' @rdname ejp
#' @export
ejp_tomorrow <- function(refresh = FALSE) {
  x <- ejp(refresh)
  if (is.null(x)) return(NULL)
  as_flag(x$demain$ejp)
}

#' PP peak days
#'
#' PP days ("jours de pointe") are the winter peak days signalled by RTE for
#' the capacity mechanism, which several supply offers pass on to customers.
#'
#' @param refresh If `TRUE`, ignore the in-memory cache.
#' @return `pp_today()` and `pp_tomorrow()` return `TRUE`, `FALSE` or `NA`
#'   (not published yet, or out of season). `pp()` returns the full answer as
#'   a list. `pp_history()` returns a data frame of past PP days since 2017.
#'   All return `NULL` with a message if the API cannot be reached.
#' @export
#' @examples
#' \donttest{
#' pp_tomorrow()
#' tail(pp_history())
#' }
pp <- function(refresh = FALSE) {
  fetch("pp.json", refresh = refresh)
}

#' @rdname pp
#' @export
pp_today <- function(refresh = FALSE) {
  x <- pp(refresh)
  if (is.null(x)) return(NULL)
  as_flag(x$aujourdhui$pp)
}

#' @rdname pp
#' @export
pp_tomorrow <- function(refresh = FALSE) {
  x <- pp(refresh)
  if (is.null(x)) return(NULL)
  as_flag(x$demain$pp)
}

#' @rdname pp
#' @export
pp_history <- function(refresh = FALSE) {
  x <- fetch("pp-historique.csv", refresh = refresh)
  if (is.null(x)) return(NULL)
  x$date <- as.Date(x$date)
  x
}

as_flag <- function(x) {
  if (is.null(x) || length(x) == 0) return(NA)
  as.logical(x)
}

#' History of French regulated electricity tariffs
#'
#' Regulated retail tariffs ("tarifs reglementes de vente", TRV) for the
#' Base, Heures creuses, Tempo and EJP options since 2013: one row per
#' effective date, option, subscribed power and price component, with the
#' official source of each value.
#'
#' @param refresh If `TRUE`, ignore the in-memory cache.
#' @return A data frame with columns `date_effet` (Date), `option`,
#'   `puissance_kva`, `composante`, `valeur`, `unite`, `ht_ttc` and
#'   `source_id`, or `NULL` with a message if the API cannot be reached.
#' @export
#' @examples
#' \donttest{
#' trv <- trv_history()
#' subset(trv, option == "tempo" & puissance_kva == 6 & ht_ttc == "TTC")
#' }
trv_history <- function(refresh = FALSE) {
  x <- fetch("trve-historique.csv", refresh = refresh)
  if (is.null(x)) return(NULL)
  x$date_effet <- as.Date(x$date_effet)
  x
}
