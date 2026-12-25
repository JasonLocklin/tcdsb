test_that("the report and its styles are written, for a name with or without quotes", {
  withr::local_dir(withr::local_tempdir())
  tcdsb_report_template_quarto(bare)
  tcdsb_report_template_quarto("quoted")
  expect_setequal(
    list.files(all.files = TRUE, no.. = TRUE),
    c("bare.qmd", "quoted.qmd", "_quarto.yml", ".Rprofile", "_extensions")
  )
})

test_that("a second run updates the styles and keeps the user's own files", {
  withr::local_dir(withr::local_tempdir())
  tcdsb_report_template_quarto(report)
  style <- "_extensions/tcdsb/_extension.yml"
  shipped <- readLines(style)
  writeLines("old", style)
  writeLines("my text", "report.qmd")
  tcdsb_report_template_quarto(report)
  expect_equal(readLines(style), shipped)
  expect_equal(readLines("report.qmd"), "my text")
})

test_that("files that lack the TCDSB line are kept, with a warning", {
  withr::local_dir(withr::local_tempdir())
  writeLines("project:", "_quarto.yml")
  writeLines("options(digits = 4)", ".Rprofile")
  expect_warning(expect_warning(tcdsb_report_template_quarto(report), "_quarto.yml"), "Rprofile")
  expect_equal(readLines("_quarto.yml"), "project:")
  expect_equal(readLines(".Rprofile"), "options(digits = 4)")
})
