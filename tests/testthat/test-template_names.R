# The files each template function would download, without the network.
downloads <- function(expr) {
  withr::local_dir(withr::local_tempdir())
  files <- character()
  local_mocked_bindings(download.file = function(url, destfile, ...) files <<- c(files, destfile))
  force(expr)
  files
}

test_that("a template function takes the name with or without quotes", {
  expect_contains(downloads(tcdsb_report_template_quarto(my_report)), "my_report.qmd")
  expect_contains(downloads(tcdsb_report_template_quarto("my_report")), "my_report.qmd")
  expect_contains(downloads(tcdsb_presentation_template_quarto(my_slides)), "my_slides.qmd")
  expect_contains(downloads(tcdsb_presentation_template_quarto("my_slides")), "my_slides.qmd")
  expect_contains(downloads(tcdsb_report_template_word("my_report")), "my_report.rmd")
})
