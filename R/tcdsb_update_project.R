#' Add the TCDSB styles to a project, or update them
#'
#' One command for a project from an earlier version of this package, a project that never had the TCDSB styles, and a project whose
#' styles are out of date. It lists what it would change. Nothing changes until `dry_run = FALSE`.
#'
#' - `_extensions/tcdsb/`, the style files, are added or replaced. Do not edit them: the next update writes over them.
#' - `_quarto.yml` gets `type: tcdsb`, so every report that says `format: typst` is a TCDSB PDF. Its other lines stay.
#' - `.Rprofile` gets a line that calls [tcdsb_defaults()]. R skips your personal `.Rprofile` in a project that has one.
#' - Reports made by earlier versions lose the header lines that name their own copies of the style files. The copies themselves stay
#'   in the folder: to go back, put the lines back. Skip the update if you changed a copy and want to keep that look.
#'
#' Nothing else in a report changes, and no file is deleted. A new project from RStudio's New Project has all this from the start.
#'
#' A website or book has a `type:` of its own. There, copy the settings under `format:` in `_extensions/tcdsb/_extension.yml` to
#' `_quarto.yml`, and put `_extensions/tcdsb/` in front of the file names.
#' @param path The project folder.
#' @param dry_run `TRUE` lists the changes. `FALSE` makes them.
#' @return The changed files, invisibly.
#' @export
#' @examples
#' project <- tempfile()
#' dir.create(project)
#' tcdsb_update_project(project)
#' tcdsb_update_project(project, dry_run = FALSE)
tcdsb_update_project <- function(path = ".", dry_run = TRUE) {
  if (!dir.exists(path)) stop("There is no folder ", path, call. = FALSE)
  styles <- outdated_styles(path)
  texts <- c(project_settings(path), old_reports(path))
  files <- c(styles, names(texts))

  if (length(files) == 0) {
    message("The TCDSB styles are up to date.")
  } else if (dry_run) {
    message("These files would be added or changed:\n", paste(" ", files, collapse = "\n"))
    message("To do it: tcdsb_update_project(dry_run = FALSE)")
  } else {
    copy_styles(path, styles)
    write_texts(path, texts)
    message("Added or changed:\n", paste(" ", files, collapse = "\n"))
  }
  report_other_settings(path)
  invisible(files)
}

# The style files that the project lacks or has in another version
outdated_styles <- function(path) {
  package <- system.file("quarto", package = "tcdsb", mustWork = TRUE)
  files <- file.path("_extensions/tcdsb", list.files(file.path(package, "_extensions/tcdsb"), recursive = TRUE))
  same <- tools::md5sum(file.path(package, files)) == tools::md5sum(file.path(path, files))
  files[!dplyr::coalesce(same, FALSE)] # NA: the project has no such file
}

copy_styles <- function(path, files) {
  if (length(files) == 0) return()
  for (folder in unique(dirname(file.path(path, files)))) {
    dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  }
  copied <- file.copy(system.file("quarto", files, package = "tcdsb"), file.path(path, files), overwrite = TRUE)
  if (!all(copied)) {
    stop("Close the programs that use these files and run this again: ", toString(files[!copied]), call. = FALSE)
  }
}

# The functions below return the new lines of each file that has to change, in a list named by file.

project_settings <- function(path) {
  config <- config_file(path)
  changed_texts(path, c(config, ".Rprofile"), list(add_project_type, add_tcdsb_defaults))
}

old_reports <- function(path) {
  reports <- list.files(path, "\\.qmd$", recursive = TRUE)
  reports <- reports[!grepl("^(_extensions|renv)/", reports)]
  changed_texts(path, reports, rep(list(use_project_styles), length(reports)))
}

changed_texts <- function(path, files, edits) {
  old <- lapply(file.path(path, files), read_text)
  new <- Map(function(edit, lines) edit(lines), edits, old)
  names(new) <- files
  new[!mapply(identical, old, new)]
}

config_file <- function(path) {
  if (file.exists(file.path(path, "_quarto.yaml"))) "_quarto.yaml" else "_quarto.yml"
}

add_project_type <- function(lines) {
  start <- grep("^project:\\s*$", lines)
  if (length(start) == 0) {
    # `project: {...}` on one line is left for a person to change
    return(if (any(grepl("^project:", lines))) lines else c("project:", "  type: tcdsb", lines))
  }
  below <- seq_along(lines) > start
  next_key <- which(below & grepl("^[^ #\\s]", lines, perl = TRUE))[1]
  type <- which(below & seq_along(lines) < dplyr::coalesce(next_key, Inf) & grepl("^\\s+type:", lines))
  if (length(type) > 0) {
    lines[type] <- sub("type:(\\s*)default\\b", "type:\\1tcdsb", lines[type])
    return(lines)
  }
  indent <- stringr::str_extract(lines[start + 1], "^ +")
  append(lines, paste0(dplyr::coalesce(indent, "  "), "type: tcdsb"), after = start)
}

add_tcdsb_defaults <- function(lines) {
  if (any(grepl("tcdsb_defaults", lines))) return(lines)
  c(lines, readLines(system.file("quarto/Rprofile", package = "tcdsb")))
}

# Earlier reports list their own copies of the style files in the header.
use_project_styles <- function(lines) {
  header_end <- grep("^---\\s*$", lines)[2]
  if (is.na(header_end)) return(lines)
  header <- lines[seq_len(header_end)]

  old <- grepl("^\\s*- *(typst-template\\.typ|typst-show\\.typ|colbreak\\.lua)\\s*$", header)
  if (!any(old)) return(lines)
  header <- header[!old]
  empty <- grepl("^\\s*(template-partials|shortcodes):\\s*$", header) & !grepl("^\\s*- ", c(header[-1], ""))
  # Quarto 1 stops at a `typst:` with nothing under it, so a report with no font of its own names the TCDSB one.
  if (!any(grepl("^\\s+mainfont:", header))) {
    header[empty] <- sub("template-partials:", "mainfont: Century Gothic", header[empty])
    empty <- empty & !grepl("mainfont", header)
  }
  c(header[!empty], lines[-seq_len(header_end)])
}

# Bytes in, bytes out: a report keeps its encoding and its Windows line endings.
read_text <- function(file) {
  if (!file.exists(file)) return(character())
  strsplit(readChar(file, file.size(file), useBytes = TRUE), "\n", fixed = TRUE)[[1]]
}

write_texts <- function(path, texts) {
  for (file in names(texts)) {
    writeBin(charToRaw(paste0(texts[[file]], "\n", collapse = "")), file.path(path, file))
  }
}

report_other_settings <- function(path) {
  config <- config_file(path)
  lines <- read_text(file.path(path, config))
  if (length(lines) > 0 && identical(lines, add_project_type(lines)) && !any(grepl("type: *tcdsb", lines))) {
    message(config, " has a project type of its own. To give it the TCDSB styles, see ?tcdsb_update_project")
  }
}
