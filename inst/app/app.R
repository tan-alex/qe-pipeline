library(shiny)
library(shinydashboard)
library(shinyjs)
library(DT)
library(dplyr)
library(QEPipeline)

source("pipeline.R", local = TRUE)
source("calculator.R", local = TRUE)
source("validation.R", local = TRUE)
source("plausible.R", local = TRUE)

ui <- dashboardPage(
  dashboardHeader(title = "QEPipeline"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Generate Regexes", tabName = "generate", icon = icon("code")),
      menuItem("Apply Regexes", tabName = "apply", icon = icon("check")),
      menuItem("Sample Size", tabName = "calculator", icon = icon("calculator")),
      menuItem("Validation", tabName = "validation", icon = icon("clipboard-check")),
      menuItem("Plausibility", tabName = "plausible", icon = icon("scale-balanced"))
    )
  ),
  dashboardBody(
    useShinyjs(),
    tags$head(tags$link(rel = "stylesheet", type = "text/css", href = "styles.css")),
    tabItems(
      tabItem("generate", generate_ui("generate")),
      tabItem("apply", apply_ui("apply")),
      tabItem("calculator", calculator_ui("calculator")),
      tabItem("validation", validation_ui("validation")),
      tabItem("plausible", plausible_ui("plausible"))
    )
  )
)

server <- function(input, output, session) {
  generate_server("generate")
  apply_server("apply")
  calculator_server("calculator")
  validation_server("validation")
  plausible_server("plausible")
}

shinyApp(ui, server)
