#' TCDSB Diverging Plots
#'
#' A diverging bar chart of survey answers with 2, 4 or 6 levels, and the total of each half beside it. Bars under 5% (times `font_size`) have no
#' label; the totals include them.
#'
#' @param df Data frame in long format
#' @param group_col Column with groups
#' @param response_col Column with responses
#' @param fct_levels Factor levels
#' @param percent_col Column with percentages
#' @param label_width Width of labels
#' @param font Font
#' @param low_colour Low end colour
#' @param high_colour High end colour
#' @param font_size Font size scale - base is 1
#' @param left_label Left hand label
#' @param right_label Right hand label
#' @param bar_width Width of bars
#'
#' @returns A ggplot object
#' @export
#'
#' @examples
#' survey <- data.frame(
#'   question = rep(c("I feel safe", "I like reading"), each = 4),
#'   response = c("Strongly disagree", "Disagree", "Agree", "Strongly agree"),
#'   percent = c(0.05, 0.15, 0.45, 0.35, 0.2, 0.3, 0.3, 0.2)
#' )
#' tcdsb_diverge_plot_function(
#'   survey,
#'   group_col = question,
#'   response_col = response,
#'   percent_col = percent,
#'   fct_levels = c("Strongly disagree", "Disagree", "Agree", "Strongly agree"),
#'   left_label = "Disagree",
#'   right_label = "Agree",
#'   font = "sans"
#' )
tcdsb_diverge_plot_function <- function(df,
                                        group_col,
                                        response_col,
                                        fct_levels,
                                        percent_col = percent,
                                        label_width = 30,
                                        font = "Century Gothic",
                                        low_colour = '#8EB8C2',
                                        high_colour = '#d2a940',
                                        font_size = 1,
                                        left_label = "Left Label",
                                        right_label = "Right Label",
                                        bar_width =  0.75) {
  check_plot_columns(df, {{ group_col }}, {{ response_col }}, {{ percent_col }})
  if (!length(fct_levels) %in% c(2, 4, 6)) {
    stop("Factor levels must be 2, 4, or 6.", call. = FALSE)
  }
  unknown <- setdiff(dplyr::pull(df, {{ response_col }}), fct_levels)
  if (length(unknown) > 0) {
    stop("`response_col` has values that are not in `fct_levels`: ", toString(unknown), call. = FALSE)
  }

  # The strongest colour is at each end, the lightest beside zero.
  n_half <- length(fct_levels) / 2
  low_levels <- fct_levels[seq_len(n_half)]
  lighter <- c(0, 0.3, 0.6)[seq_len(n_half)]
  level_colours <- c(colorspace::lighten(low_colour, lighter), rev(colorspace::lighten(high_colour, lighter)))

  # In each group the bars follow one another in level order, shifted left by the total of the low levels: that puts zero between
  # the two halves, also when a group has no row for some level.
  bars <- df |>
    dplyr::ungroup() |>
    dplyr::mutate({{ response_col }} := factor({{ response_col }}, levels = fct_levels)) |>
    dplyr::arrange({{ group_col }}, {{ response_col }}) |>
    dplyr::mutate(
      left_total = sum(({{ percent_col }})[{{ response_col }} %in% low_levels]),
      right_total = sum({{ percent_col }}) - left_total,
      middle_point = cumsum({{ percent_col }}) - {{ percent_col }} / 2 - left_total,
      .by = {{ group_col }}
    )
  wide_bars <- bars |> dplyr::filter({{ percent_col }} >= 0.05 * font_size)
  group_totals <- bars |> dplyr::distinct({{ group_col }}, left_total, right_total)
  title_height <- nrow(group_totals) + 0.75

  # The bars run from -1 to 1: the totals stand just outside them, at -1.1 and 1.1.
  ggplot2::ggplot(bars) +
    ggplot2::geom_tile(
      ggplot2::aes(x = middle_point, y = {{ group_col }}, width = {{ percent_col }}, fill = {{ response_col }}),
      height = bar_width
    ) +
    ggplot2::geom_vline(xintercept = 0, colour = "black", linewidth = 0.25) +
    ggplot2::geom_text(
      ggplot2::aes(x = middle_point, y = {{ group_col }}, label = scales::percent({{ percent_col }}, accuracy = 1)),
      data = wide_bars,
      size = 3 * font_size,
      family = font
    ) +
    ggplot2::geom_text(
      ggplot2::aes(x = -1.1, y = {{ group_col }}, label = scales::percent(left_total, accuracy = 1)),
      data = group_totals,
      size = 4 * font_size,
      family = font,
      fontface = "bold"
    ) +
    diverge_plot_title(left_label, x = -1, y = title_height, font, font_size) +
    ggplot2::geom_text(
      ggplot2::aes(x = 1.1, y = {{ group_col }}, label = scales::percent(right_total, accuracy = 1)),
      data = group_totals,
      size = 4 * font_size,
      family = font,
      fontface = "bold"
    ) +
    diverge_plot_title(right_label, x = 1, y = title_height, font, font_size) +
    ggplot2::scale_x_continuous(limits = c(-1.1, 1.1)) +
    # drop = FALSE: the legend shows every level, also one that nobody chose.
    ggplot2::scale_fill_manual(values = stats::setNames(level_colours, fct_levels), drop = FALSE) +
    diverge_plot_look(font, font_size, label_width) +
    ggplot2::theme(
      panel.grid.major.x = ggplot2::element_line(colour = "grey90"),
      legend.location = "plot" # centred on the whole plot: long question labels pushed it off the right edge
    )
}

# The three helpers below also serve tcdsb_diverge_plot_other_function(), so that the two line up side by side.

check_plot_columns <- function(df, group_col, response_col, percent_col) {
  if (!is.character(dplyr::pull(df, {{ group_col }}))) {
    stop("`group_col` must be of type character.", call. = FALSE)
  }
  if (!is.character(dplyr::pull(df, {{ response_col }}))) {
    stop("`response_col` must be of type character.", call. = FALSE)
  }
  if (!is.numeric(dplyr::pull(df, {{ percent_col }}))) {
    stop("`percent_col` must be of type numeric.", call. = FALSE)
  }
}

# A title inside the plot, above the bars.
diverge_plot_title <- function(label, x, y, font, font_size) {
  ggplot2::annotate("text", x = x, y = y, label = label, size = 4 * font_size, family = font, fontface = "bold")
}

diverge_plot_look <- function(font, font_size, label_width) {
  list(
    ggplot2::coord_cartesian(clip = "off"), # the titles are outside the panel
    ggplot2::scale_y_discrete(labels = \(x) stringr::str_wrap(x, width = label_width)),
    ggplot2::labs(x = NULL, y = NULL),
    tcdsb_ggplot_theme(text_scale = font_size),
    ggplot2::theme(
      text = ggplot2::element_text(family = font),
      plot.margin = ggplot2::unit(c(4, 1, 1, 1), "lines"), # room above for the titles
      panel.grid.major.y = ggplot2::element_blank(),
      axis.text.x = ggplot2::element_blank()
    )
  )
}
