test_that("today and tomorrow come from the API answer", {
  old <- options(jourtempo.base_url = fixtures_url())
  on.exit({options(old); jt_clear_cache()})
  jt_clear_cache()

  expect_equal(tempo_today(), "blanc")
  expect_equal(tempo_tomorrow(), "inconnu")
  expect_identical(tempo_days_left("red"), tempo_days_left("rouge"))
  expect_type(tempo_days_left("rouge"), "integer")
  expect_match(jt_attribution(), "RTE")
})

test_that("EJP and PP flags are TRUE, FALSE or NA", {
  old <- options(jourtempo.base_url = fixtures_url())
  on.exit({options(old); jt_clear_cache()})
  jt_clear_cache()

  expect_false(ejp_today())
  expect_true(is.na(ejp_tomorrow()))
  expect_false(pp_today())
  expect_true(is.na(pp_tomorrow()))
  expect_equal(ejp()$saison$quota, 22)
})

test_that("tables are data frames with dates", {
  old <- options(jourtempo.base_url = fixtures_url())
  on.exit({options(old); jt_clear_cache()})
  jt_clear_cache()

  h <- tempo_history()
  expect_s3_class(h, "data.frame")
  expect_named(h, c("date", "colour", "season"))
  expect_s3_class(h$date, "Date")
  expect_equal(levels(h$colour), c("bleu", "blanc", "rouge"))
  expect_equal(h$date[1], as.Date("2014-09-01"))

  s <- tempo_seasons()
  expect_s3_class(s$premier_rouge, "Date")
  expect_equal(s$nb_rouge[1], 22)

  expect_s3_class(trv_history()$date_effet, "Date")
  expect_s3_class(pp_history()$date, "Date")
})

test_that("an unreachable API gives NULL and a message, not an error", {
  old <- options(jourtempo.base_url = "file:///nonexistent-jourtempo-dir")
  on.exit({options(old); jt_clear_cache()})
  jt_clear_cache()

  expect_message(x <- tempo_today(), "Could not read")
  expect_null(x)
  expect_message(y <- tempo_history(), "Could not read")
  expect_null(y)
})

test_that("answers are cached until perime_apres", {
  old <- options(jourtempo.base_url = fixtures_url())
  on.exit({options(old); jt_clear_cache()})
  jt_clear_cache()

  tempo()
  options(jourtempo.base_url = "file:///nonexistent-jourtempo-dir")
  expect_silent(x <- tempo_today())
  expect_equal(x, "blanc")
})
