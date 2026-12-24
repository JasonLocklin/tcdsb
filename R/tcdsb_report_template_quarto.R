#' Report Template - Quarto PDF
#' A function that downloads an .qmd template and associate .typ and .lua files for a TCDSB themed report template.
#' @param report_name Name of the new document, without its extension; with or without quotes.
#' @return
#' Templates and scripts to create the report
#' @examples
#' #tcdsb_report_template_quarto("test_report")
#'
#' @export

tcdsb_report_template_quarto <- function(report_name){
  report_name <- as.character(substitute(report_name)) # takes my_report and "my_report"
  # report_name <- "report_template"

  if(file.exists("assets")){
  } else{
    dir.create("assets")
  }

  if(file.exists("R")){
  } else{
    dir.create("R")
  }

  # Download .qmd ----

  download.file("https://raw.githubusercontent.com/grousell/tcdsb/master/templates/tcdsb_report_template.qmd",
                destfile = glue::glue("{report_name}.qmd")
  )

  # Download .typ files ----
  download.file("https://raw.githubusercontent.com/grousell/tcdsb/refs/heads/master/templates/typst-show.typ",
                destfile = "typst-show.typ"
                )

  download.file("https://raw.githubusercontent.com/grousell/tcdsb/refs/heads/master/templates/typst-template.typ",
                destfile = "typst-template.typ"
  )

  # Download .lua files ----
  download.file("https://raw.githubusercontent.com/grousell/tcdsb/refs/heads/master/templates/colbreak.lua",
                destfile = "colbreak.lua"
  )


  # Download TCDSB images ----
  download.file("https://github.com/grousell/tcdsb/blob/master/assets/mysp_three_lines.png?raw=true",
                destfile = "assets/mysp_three_lines.png",
                mode = "wb")

  download.file("https://github.com/grousell/tcdsb/blob/master/assets/tcdsb_logo_maroon.png?raw=true",
                destfile = "assets/tcdsb_logo_maroon.png",
                mode = "wb")

  download.file("https://github.com/grousell/tcdsb/blob/master/assets/r_a_logo.png?raw=true",
                destfile = "assets/r_a_logo.png",
                mode = "wb")

  }
