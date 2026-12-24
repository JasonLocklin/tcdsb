agreement <- c("Strongly disagree", "Disagree", "Agree", "Strongly agree")

plot_one_group <- function(...) {
  percents <- c(...)
  df <- data.frame(question = "Q1", response = names(percents), percent = unname(percents))
  # Still grouped, as count() often leaves it
  tcdsb_diverge_plot_function(dplyr::group_by(df, question), question, response, agreement)
}
# Read from the built plot: where each bar starts, and the two totals.
bar_starts <- function(plot) round(ggplot2::layer_data(plot, 1)$xmin, 2)
totals <- function(plot) c(ggplot2::layer_data(plot, 4)$label, ggplot2::layer_data(plot, 6)$label)

test_that("bars meet at zero between the disagree and the agree levels", {
  plot <- plot_one_group("Strongly disagree" = 0.1, "Disagree" = 0.2, "Agree" = 0.3, "Strongly agree" = 0.4)
  expect_equal(bar_starts(plot), c(-0.3, -0.2, 0, 0.3))
  expect_equal(totals(plot), c("30%", "70%"))
})

test_that("a level nobody chose changes neither zero nor the totals", {
  plot <- plot_one_group("Strongly disagree" = 0.2, "Disagree" = 0.3, "Strongly agree" = 0.5)
  expect_equal(bar_starts(plot), c(-0.5, -0.3, 0))
  expect_equal(totals(plot), c("50%", "50%"))
  expect_equal(totals(plot_one_group("Agree" = 1)), c("0%", "100%"))
})

test_that("a response that is not one of the levels is an error", {
  expect_error(plot_one_group("Disagree" = 0.4, "agree" = 0.6), "agree")
})

test_that("a bar too narrow for a label has none, and the total counts it", {
  plot <- plot_one_group("Strongly disagree" = 0.02, "Disagree" = 0.18, "Agree" = 0.8)
  expect_equal(ggplot2::layer_data(plot, 3)$label, c("18%", "80%"))
  expect_equal(totals(plot), c("20%", "80%"))
})

test_that("the plot of other answers has a bar for each group, with its title above them", {
  neutral <- data.frame(question = c("Q1", "Q2"), response = "Neutral", percent = c(0.05, 0))
  plot <- tcdsb_diverge_plot_other_function(neutral, question, response, percent, label = "Neutral")
  expect_equal(ggplot2::layer_data(plot, 2)$label, c("5%", "0%"))
  expect_equal(ggplot2::layer_data(plot, 3)$y, 2.75)
})
