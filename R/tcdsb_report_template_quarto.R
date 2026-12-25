#' Report Template - Quarto PDF
#' Creates a TCDSB report from the package's `.qmd` template.
#'
#' The report itself only says `format: typst`. The project gives the PDF the
#' TCDSB look, so the same file renders in Quarto's plain style anywhere else.
#' Other PDF reports in the project take the look too, where they set none of
#' their own. What the project lacks is added; [tcdsb_update_project()] lists
#' the files. Files of yours that exist are never changed here.
#'
#' `pdf-standard: ua-1` in the report makes an accessible PDF. Every figure then
#' needs a `fig-alt`, the text that a screen reader reads, or the render stops.
#' @param report_name Name of the new document, without its extension; with or without quotes.
#' @return
#' Templates and scripts to create the report
#' @examples
#' #tcdsb_report_template_quarto(test_report)
#'
#' @export

tcdsb_report_template_quarto <- function(report_name) {
  report_name <- as.character(substitute(report_name)) # a bare or a quoted name
  file.copy(
    system.file("quarto/tcdsb_report_template.qmd", package = "tcdsb", mustWork = TRUE),
    paste0(report_name, ".qmd")
  )

  copy_styles(".", outdated_styles("."))
  settings <- project_settings(".")
  yours <- file.exists(names(settings))
  write_texts(".", settings[!yours])
  if (any(yours)) {
    warning(
      toString(names(settings)[yours]), " need a line for the full TCDSB look. To add it: tcdsb_update_project()",
      call. = FALSE
    )
  }
  invisible()
}
