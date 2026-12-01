#' @importFrom magrittr %>%
#' @importFrom tibble tibble
#' @importFrom pdftools pdf_text
#' @importFrom rvest read_html html_text
#' @importFrom officer read_docx docx_summary
#' @importFrom tools file_ext
#' @importFrom dplyr mutate select filter bind_rows
#' @importFrom stringr str_split str_detect str_extract regex
#' @importFrom readr read_csv write_csv
#' @importFrom readxl read_excel
#' @importFrom writexl write_xlsx
#' @import openxlsx
#' @import shiny
#' @import DT
#' @import shinydashboard
NULL


if (getRversion() >= "2.15.1") {
  utils::globalVariables(c("node_position", "..connection_name"))
}

.onLoad <- function(libname, pkgname) {
  required_packages <- c("writexl", "readr", "readxl", "dplyr",
                         "stringr", "openxlsx", "shiny", "DT", "shinydashboard")

  missing_packages <- required_packages[!(required_packages %in% installed.packages()[, "Package"])]

  if (length(missing_packages) > 0) {
    message("Installing missing packages: ", paste(missing_packages, collapse = ", "))
    install.packages(missing_packages)
  }
}
