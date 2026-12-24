#' Connect to the research data repository (defunct)
#'
#' \strong{Defunct.} Calling it is an error. Connect with \code{DBI::dbConnect()} directly: RStudio updates its Connections tab only
#' when it sees a literal \code{DBI::dbConnect()} line in the code, so a connection made inside this helper did not appear there. The connection patterns that this page used
#' to show are in the article "Connecting to the data repository" on the package website.
#'
#' @param ... Ignored.
#'
#' @return Does not return: always an error.
#' @export
tcdsb_connect_data_repo <- function(...) {
  .Defunct(
    "DBI::dbConnect",
    package = "tcdsb",
    msg = paste(
      "tcdsb_connect_data_repo() is defunct. Connect with DBI::dbConnect() directly:",
      "see the article 'Connecting to the data repository' (https://grousell.github.io/tcdsb/articles/data_repo_connections.html)."
    )
  )
}
