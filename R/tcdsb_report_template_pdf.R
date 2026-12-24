#' Create a LaTeX PDF report (defunct)
#'
#' \strong{Defunct.} Calling it is an error. PDF reports are made with Typst, which needs no LaTeX installation: use
#' \code{\link{tcdsb_report_template_quarto}()}.
#'
#' @param ... Ignored.
#'
#' @return Does not return: always an error.
#' @export
tcdsb_report_template_pdf <- function(...) {
  .Defunct("tcdsb_report_template_quarto", package = "tcdsb")
}
