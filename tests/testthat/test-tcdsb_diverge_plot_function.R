agreement <- c("Strongly disagree", "Disagree", "Agree", "Strongly agree")

# Where each bar starts and ends, and the two totals, read from the built plot.
bars <- function(plot) {
  layer <- ggplot2::layer_data(plot, 1)
  round(data.frame(from = layer$xmin, to = layer$xmax), 2)
}
totals <- function(plot) c(ggplot2::layer_data(plot, 4)$label, ggplot2::layer_data(plot, 6)$label)

one_group <- function(...) {
  percents <- c(...)
  # Still grouped, as count() often leaves it
  data.frame(question = "Q1", response = names(percents), percent = unname(percents)) |>
    dplyr::group_by(question)
}

test_that("bars meet at zero between the disagree and the agree levels", {
  df <- one_group("Strongly disagree" = 0.1, "Disagree" = 0.2, "Agree" = 0.3, "Strongly agree" = 0.4)
  plot <- tcdsb_diverge_plot_function(df, question, response, agreement)
  expect_equal(bars(plot), data.frame(from = c(-0.3, -0.2, 0, 0.3), to = c(-0.2, 0, 0.3, 0.7)))
  expect_equal(totals(plot), c("30%", "70%"))
})

test_that("a level nobody chose does not move the others across zero", {
  no_agree <- one_group("Strongly disagree" = 0.2, "Disagree" = 0.3, "Strongly agree" = 0.5)
  plot <- tcdsb_diverge_plot_function(no_agree, question, response, agreement)
  expect_equal(bars(plot), data.frame(from = c(-0.5, -0.3, 0), to = c(-0.3, 0, 0.5)))
  expect_equal(totals(plot), c("50%", "50%"))
})

test_that("both totals are shown when an end level is missing", {
  no_ends <- one_group("Disagree" = 0.4, "Agree" = 0.6)
  expect_equal(totals(tcdsb_diverge_plot_function(no_ends, question, response, agreement)), c("40%", "60%"))
  only_agree <- one_group("Agree" = 1)
  expect_equal(totals(tcdsb_diverge_plot_function(only_agree, question, response, agreement)), c("0%", "100%"))
})

test_that("a response that is not one of the levels is an error", {
  df <- one_group("Disagree" = 0.4, "agree" = 0.6)
  expect_error(tcdsb_diverge_plot_function(df, question, response, agreement), "agree")
})

test_that("it works when dplyr is not attached", {
  df <- one_group("Disagree" = 0.4, "Agree" = 0.6)
  expect_false("package:dplyr" %in% search())
  expect_no_error(tcdsb_diverge_plot_function(df, question, response, agreement))
})
