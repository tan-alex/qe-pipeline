#' @export
launchShinyApp <- function(appname) {
  appDir <- system.file(appname, package = "qestats")
  if (appDir == "") {
    stop("Could not find Shiny app directory. Try re-installing `qestats`.", call. = FALSE)
  }
  shiny::runApp(appDir, display.mode = "normal")
}
