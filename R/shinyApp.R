#' Run the QEPipeline app
#'
#' Opens a Shiny app for drafting and applying regexes, sample size
#' calculations, code validation and code plausibility checks.
#'
#' @importFrom shinydashboard dashboardPage
#' @importFrom shinyjs useShinyjs
#' @importFrom DT DTOutput
#' @export
run_app <- function() {
  dir <- system.file("app", package = "QEPipeline")
  if (dir == "") stop("Could not find the app. Try re-installing QEPipeline.", call. = FALSE)
  shiny::runApp(dir, display.mode = "normal")
}
