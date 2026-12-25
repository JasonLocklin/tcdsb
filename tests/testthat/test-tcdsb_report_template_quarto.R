test_that("the report and its styles are written, for a name with or without quotes", {
  withr::local_dir(withr::local_tempdir())
  tcdsb_report_template_quarto(bare)
  tcdsb_report_template_quarto("quoted")
  expect_setequal(
    list.files(all.files = TRUE, no.. = TRUE),
    c("bare.qmd", "quoted.qmd", "_quarto.yml", ".Rprofile", "_extensions")
  )
})

test_that("the analyst's own files are never changed", {
  withr::local_dir(withr::local_tempdir())
  own <- c("_quarto.yml" = "project:", .Rprofile = "options(digits = 4)", report.qmd = "my text")
  for (file in names(own)) writeLines(own[[file]], file)
  expect_warning(tcdsb_report_template_quarto(report), "_quarto.yml, .Rprofile need")
  for (file in names(own)) expect_equal(readLines(file), own[[file]])
})
