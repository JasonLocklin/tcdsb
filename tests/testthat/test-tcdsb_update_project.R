new_folder <- function(..., env = parent.frame()) {
  folder <- withr::local_tempdir(.local_envir = env)
  files <- list(...)
  for (file in names(files)) writeLines(files[[file]], file.path(folder, file))
  folder
}
update <- function(folder) suppressMessages(tcdsb_update_project(folder, dry_run = FALSE))
read <- function(folder, file) readLines(file.path(folder, file))

old_header <- c(
  "---", "title: T", "format: ", "  typst:", "    # font-paths: assets/fonts", "    mainfont: Century Gothic", "    template-partials:",
  "      - typst-template.typ", "      - typst-show.typ", "  gfm: ", "    fig-dpi: 300", "shortcodes:", "  - colbreak.lua", "# filters:", "---"
)

test_that("a dry run lists the changes and makes none", {
  folder <- new_folder(old.qmd = old_header)
  expect_message(tcdsb_update_project(folder), "old.qmd")
  expect_equal(list.files(folder, all.files = TRUE, no.. = TRUE), "old.qmd")
  expect_error(tcdsb_update_project(file.path(folder, "none"), dry_run = FALSE), "no folder")
})

test_that("a project without the styles gets them, and a second run finds nothing to do", {
  folder <- new_folder(plain.qmd = c("---", "format: typst", "---"))
  update(folder)
  expect_equal(read(folder, "_quarto.yml"), c("project:", "  type: tcdsb"))
  expect_match(read(folder, ".Rprofile"), "tcdsb_defaults", all = FALSE)
  expect_equal(read(folder, "plain.qmd"), c("---", "format: typst", "---"))
  expect_message(tcdsb_update_project(folder), "up to date")

  writeLines("old", file.path(folder, "_extensions/tcdsb/typst-show.typ"))
  expect_equal(update(folder), "_extensions/tcdsb/typst-show.typ")
})

test_that("existing settings are kept, with the TCDSB line added", {
  folder <- new_folder(
    "_quarto.yml" = c("project:", "    title: Mine", "format:", "  html:", "    type: x"),
    .Rprofile = 'source("renv/activate.R")'
  )
  update(folder)
  expect_equal(read(folder, "_quarto.yml"), c("project:", "    type: tcdsb", "    title: Mine", "format:", "  html:", "    type: x"))
  expect_equal(read(folder, ".Rprofile")[1], 'source("renv/activate.R")')
  expect_equal(add_project_type(c("project:", "  type: default")), c("project:", "  type: tcdsb"))
  expect_equal(add_project_type("lang: fr"), c("project:", "  type: tcdsb", "lang: fr"))
})

test_that("a website keeps its type, with a message", {
  site <- c("project:", "  type: website")
  folder <- new_folder("_quarto.yml" = site)
  expect_message(tcdsb_update_project(folder, dry_run = FALSE), "type of its own")
  expect_equal(read(folder, "_quarto.yml"), site)
})

test_that("a report from an earlier version loses only the lines that name its own style files", {
  body <- c("", "- colbreak.lua in the text stays", "caf\u00e9")
  folder <- new_folder(old.qmd = c(old_header, body), typst_template.typ = "mine")
  update(folder)
  expect_equal(read(folder, "old.qmd"), c(old_header[-c(7:9, 12:13)], body))
  expect_equal(read(folder, "typst_template.typ"), "mine")

  no_font <- use_project_styles(old_header[-6])
  expect_true("    mainfont: Century Gothic" %in% no_font) # `typst:` is never left empty
  other_partial <- append(old_header, "      - mine.typ", after = 9)
  expect_contains(use_project_styles(other_partial), c("    template-partials:", "      - mine.typ"))
})

test_that("Windows line endings are kept", {
  folder <- withr::local_tempdir()
  file <- file.path(folder, "old.qmd")
  writeBin(charToRaw(paste0(old_header, "\r\n", collapse = "")), file)
  update(folder)
  expect_equal(readChar(file, 1e4), paste0(old_header[-c(7:9, 12:13)], "\r\n", collapse = ""))
})
