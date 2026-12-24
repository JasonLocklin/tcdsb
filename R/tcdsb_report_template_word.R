
#' Report Template - Word
#' A function that downloads an .Rmd template, .R script and Word templates for a TCDSB themed report template.
#' @param report_name Name of the new document, without its extension; with or without quotes.
#' @return
#' Templates and scripts to create the report
#' @export
#'
#' @examples
#' #tcdsb_report_template_word("test_report")

tcdsb_report_template_word <- function(report_name){
  report_name <- as.character(substitute(report_name)) # takes my_report and "my_report"

  if(file.exists("assets")){
  } else{
    dir.create("assets")
  }

  if(file.exists("R")){
  } else{
    dir.create("R")
  }

  # Download .R file to create the title page ----
  download.file("https://raw.githubusercontent.com/grousell/tcdsb/refs/heads/master/templates/01_create_word_coverpage.R",
                destfile = "R/01_create_word_coverpage.R"
  )

  # Download cover page template ----
  download.file("https://github.com/grousell/tcdsb/raw/refs/heads/master/templates/tcdsb_word_cover_page_template.docx",
                destfile = "assets/tcdsb_word_cover_page_template.docx",
                mode = "wb"
  )

  # Download report template ----
  download.file("https://github.com/grousell/tcdsb/raw/refs/heads/master/templates/tcdsb_word_template.docx",
                destfile = "assets/tcdsb_word_template.docx",
                mode = "wb"
  )

  # Download .rmd ----
  download.file("https://raw.githubusercontent.com/grousell/tcdsb/refs/heads/master/templates/tcdsb_report_template_word.Rmd",
                destfile = glue::glue("{report_name}.rmd")
  )
}


