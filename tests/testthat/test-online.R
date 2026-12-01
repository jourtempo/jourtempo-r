test_that("the live API answers", {
  skip_on_cran()
  skip_if(Sys.getenv("JOURTEMPO_ONLINE") != "true", "set JOURTEMPO_ONLINE=true")
  jt_clear_cache()
  expect_true(tempo_today() %in% c("bleu", "blanc", "rouge"))
  expect_true(tempo_tomorrow() %in% c("bleu", "blanc", "rouge", "inconnu"))
  expect_gt(nrow(tempo_history()), 4000)
})
