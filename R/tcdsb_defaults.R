#' TCDSB look for ordinary plots and tables
#'
#' For the rest of the R session, plots made with `ggplot2` and tables made
#' with `gt()` start out in the TCDSB look. A project's `.Rprofile` calls this,
#' so a report needs no TCDSB code and still runs where this package is missing.
#' Settings in the report win. For a table with none of this, use `gt::gt()`.
#' @export

tcdsb_defaults <- function() {
  brand <- tcdsb_colours_fonts()
  colours <- c(brand$tcdsb_board_color, brand$tcdsb_palette[c(7, 3, 6, 1, 8, 4, 5, 2, 9, 10)])
  options(ggplot2.discrete.colour = colours, ggplot2.discrete.fill = colours)
  ggplot2::theme_set(ggplot2::theme_gray() + tcdsb_ggplot_theme())

  # gt has no theme setting, so library(gt) also puts this gt() in front of its own
  styled_gt <- function(...) {
    gt::gt(...) |>
      gt::tab_options(heading.background.color = brand$tcdsb_board_color) |>
      gt::opt_table_font(font = brand$tcdsb_font)
  }
  setHook(packageEvent("gt", "attach"), function(...) {
    attach(list(gt = styled_gt), name = "tcdsb_defaults", warn.conflicts = FALSE)
  })
  invisible()
}
