# The tests read small copies of the API files kept in fixtures/, so they run
# offline and do not depend on today's colour.
fixtures_url <- function() {
  paste0("file://", normalizePath(test_path("fixtures"), winslash = "/"))
}
