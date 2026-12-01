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
#' @importFrom stats phyper pt qhyper quantile sd
NULL

if (getRversion() >= "2.15.1") {
  utils::globalVariables(c("..connection_name", "df"))
}
