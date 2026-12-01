#' @keywords internal
"_PACKAGE"

.cache <- new.env(parent = emptyenv())

base_url <- function() {
  getOption("jourtempo.base_url", "https://jourtempo.fr/api/v1")
}

user_agent <- function() {
  paste0("jourtempo R package/", utils::packageVersion("jourtempo"),
         " (https://github.com/jourtempo/jourtempo-r)")
}

# Read a file from the API as text. Returns NULL with a message when the
# server cannot be reached, as CRAN policy asks of packages using the web.
read_text <- function(file) {
  url <- paste0(base_url(), "/", file)
  old <- options(timeout = max(30, getOption("timeout")))
  on.exit(options(old), add = TRUE)
  txt <- tryCatch({
    con <- if (grepl("^https?://", url)) {
      url(url, headers = c("User-Agent" = user_agent()))
    } else {
      file(sub("^file://", "", url))
    }
    on.exit(close(con), add = TRUE)
    paste(readLines(con, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  }, error = function(e) {
    message("Could not read ", url, ": ", conditionMessage(e))
    NULL
  }, warning = function(w) {
    message("Could not read ", url, ": ", conditionMessage(w))
    NULL
  })
  txt
}

# Cached fetch. JSON answers carry `perime_apres` (the time after which the
# data may change); CSV files are kept for one hour.
fetch <- function(file, refresh = FALSE) {
  hit <- .cache[[file]]
  if (!refresh && !is.null(hit) && Sys.time() < hit$expires) {
    return(hit$value)
  }
  txt <- read_text(file)
  if (is.null(txt)) return(NULL)
  if (grepl("\\.json$", file)) {
    value <- jsonlite::fromJSON(txt, simplifyVector = TRUE)
    expires <- parse_time(value$perime_apres)
  } else {
    value <- utils::read.csv(text = txt, stringsAsFactors = FALSE,
                             na.strings = "", encoding = "UTF-8")
    expires <- NA
  }
  if (is.na(expires)) expires <- Sys.time() + 3600
  assign(file, list(value = value, expires = expires), envir = .cache)
  value
}

parse_time <- function(x) {
  if (is.null(x) || !is.character(x) || !nzchar(x)) return(as.POSIXct(NA))
  # "2026-12-02T12:00:00+01:00" -> drop the colon in the offset for strptime
  x <- sub("([+-][0-9]{2}):([0-9]{2})$", "\\1\\2", x)
  as.POSIXct(x, format = "%Y-%m-%dT%H:%M:%S%z", tz = "UTC")
}

#' Clear the in-memory cache
#'
#' Answers are kept in memory until the time given by the API
#' (`perime_apres`), because the Tempo colour changes only once a day.
#' Call this to force the next request to go to the server.
#'
#' @return `NULL`, invisibly.
#' @export
#' @examples
#' jt_clear_cache()
jt_clear_cache <- function() {
  rm(list = ls(envir = .cache, all.names = TRUE), envir = .cache)
  invisible(NULL)
}

#' Source credit to display with the data
#'
#' The data are free to reuse provided the source is credited. This returns
#' the credit line sent by the API with every answer.
#'
#' @return A character string, or `NULL` if the API cannot be reached.
#' @export
#' @examples
#' \donttest{
#' jt_attribution()
#' }
jt_attribution <- function() {
  x <- fetch("tempo.json")
  if (is.null(x)) return(NULL)
  x$attribution
}
