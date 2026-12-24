#' TCDSB Diverging Plots - Other
#' A function to create plots of other responses (i.e. Missing, Neutral) to pair
#' with TCDSB Diverging Plots
#'
#' @param df Data frame in long format, with a row for every group of the plot beside it, also where the percentage is 0: this plot
#'   does not show the names of its groups, so a missing one would shift its bars
#' @param group_col Column with groups
#' @param response_col Column with responses
#' @param percent_col Column with percentages
#' @param label Label for chart
#' @param font Font
#' @param bar_color Bar color (defaults to grey)
#' @param label_width Width of labels
#' @param legend_width Width of legend
#' @param x_max Max of x-axis. Can be adjusted for appearance
#' @param font_size Font size scale - base is 1
#' @param bar_width Width of bars
#'
#' @returns A ggplot to be paired with tcdsb_diverge_plot
#' @export
#'
#' @examples
#' neutral <- data.frame(
#'   question = c("I feel safe", "I like reading"),
#'   response = "Neutral",
#'   percent = c(0.05, 0.2)
#' )
#' tcdsb_diverge_plot_other_function(neutral, question, response, percent, label = "Neutral", font = "sans")
tcdsb_diverge_plot_other_function <- function(df,
                                        group_col,
                                        response_col,
                                        percent_col,
                                        label,
                                        font = "Century Gothic",
                                        bar_color = "grey70",
                                        label_width = 30,
                                        legend_width = 10,
                                        x_max = 1,
                                        font_size = 1,
                                        bar_width =  0.75) {
  check_plot_columns(df, {{ group_col }}, {{ response_col }}, {{ percent_col }})
  n_groups <- dplyr::n_distinct(dplyr::pull(df, {{ group_col }}))

  ggplot2::ggplot(df) +
    ggplot2::geom_col(
      ggplot2::aes(x = {{ percent_col }}, y = {{ group_col }}, fill = {{ response_col }}),
      width = bar_width
    ) +
    ggplot2::geom_text(
      ggplot2::aes(x = {{ percent_col }}, y = {{ group_col }}, label = scales::percent({{ percent_col }}, accuracy = 1)),
      hjust = -0.6, # to the right of the bar's end
      size = 3 * font_size,
      family = font
    ) +
    diverge_plot_title(label, x = x_max / 2, y = n_groups + 0.75, font, font_size) +
    ggplot2::scale_x_continuous(limits = c(0, x_max), expand = ggplot2::expansion()) +
    ggplot2::scale_fill_manual(values = bar_color, labels = \(x) stringr::str_wrap(x, width = legend_width)) +
    diverge_plot_look(font, font_size, label_width) +
    ggplot2::theme(
      axis.text.y = ggplot2::element_blank(), # the diverging plot beside it names the groups
      legend.position = "none"
    )
}
