test_that("a new project has the styles with no second command, and the report when its box is ticked", {
  project <- file.path(withr::local_tempdir(), "new")
  tcdsb_project(project)
  expect_message(tcdsb_update_project(project), "up to date")
  expect_match(readLines(file.path(project, "_quarto.yml")), "output-dir: output", all = FALSE)
  expect_false(dir.exists(file.path(project, "reports")))

  tcdsb_project(file.path(project, "second"), include_pdf_report = TRUE)
  expect_true(file.exists(file.path(project, "second/reports/report.qmd")))
})
