#' Report Template - Quarto PDF
#' Creates a TCDSB report from the package's `.qmd` template.
#'
#' The report itself only says `format: typst`. The project gives the PDF the
#' TCDSB look, so the same file renders in Quarto's plain style anywhere else.
#' Other PDF reports in the project take the look too, where they set none of
#' their own. Three things are added to the working directory:
#'
#' - `_extensions/tcdsb/`, the style files. Running this again replaces them.
#' - `_quarto.yml`, if there is none, with `type: tcdsb` under `project:`.
#' - `.Rprofile`, if there is none, which calls [tcdsb_defaults()]. R then skips
#'   your personal `.Rprofile` in this project.
#'
#' `pdf-standard: ua-1` in the report makes an accessible PDF. Every figure then
#' needs a `fig-alt`, the text that a screen reader reads, or the render stops.
#'
#' A website or book has a `type:` of its own. There, copy the settings under
#' `format:` in `_extensions/tcdsb/_extension.yml` to `_quarto.yml`, and put
#' `_extensions/tcdsb/` in front of the file names.
#' @param report_name Name of the new document, without its extension; with or without quotes.
#' @return
#' Templates and scripts to create the report
#' @examples
#' #tcdsb_report_template_quarto(test_report)
#'
#' @export

tcdsb_report_template_quarto <- function(report_name) {
  report_name <- as.character(substitute(report_name)) # a bare or a quoted name
  files <- system.file("quarto", package = "tcdsb", mustWork = TRUE)
  file.copy(file.path(files, "tcdsb_report_template.qmd"), paste0(report_name, ".qmd"))

  dir.create("_extensions", showWarnings = FALSE)
  file.copy(file.path(files, "_extensions/tcdsb"), "_extensions", recursive = TRUE, overwrite = TRUE)
  if (!file.exists("_quarto.yml")) {
    file.copy(file.path(files, "_quarto.yml"), "_quarto.yml")
  } else if (!any(grepl("type: *tcdsb", readLines("_quarto.yml", warn = FALSE)))) {
    warning("Reports here will look plain until _quarto.yml names the TCDSB styles. See ?tcdsb_report_template_quarto")
  }
  if (!file.exists(".Rprofile")) {
    file.copy(file.path(files, "Rprofile"), ".Rprofile")
  } else if (!any(grepl("tcdsb_defaults", readLines(".Rprofile", warn = FALSE)))) {
    warning("Plots and tables here will look plain until .Rprofile ends with this line: try(tcdsb::tcdsb_defaults())")
  }
}
