test_that("the LaTeX report is defunct and points to the Typst one", {
  expect_error(tcdsb_report_template_pdf(my_report), "tcdsb_report_template_quarto", class = "defunctError")
})
