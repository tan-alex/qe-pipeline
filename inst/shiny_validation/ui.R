library(shiny)
library(shinyjs)

ui <- fluidPage(
  useShinyjs(),  # Initialize shinyjs
  titlePanel("Code Validation"),

  tags$head(
    tags$link(rel = "stylesheet", type = "text/css", href = "styles.css")
  ),

  sidebarLayout(
    sidebarPanel(
      id = "sidebar",
      conditionalPanel(
        condition ="false",
        numericInput("base_rate", "Base Rate:", min = 0, max = 1, value = 0.1)
      ),
      conditionalPanel(
        condition = "output.fileUploaded",
        sliderInput("FDR", "False Discovery Rate (FDR):", min = 0, max = 0.2, value = 0.05),
        sliderInput("FOR", "False Omission Rate (FOR):", min = 0, max = 0.2, value = 0.05)
      ),
      uiOutput("text_column_ui"),
      uiOutput("binary_column_ui"),
      conditionalPanel(
        condition = "output.fileUploaded",
        selectInput("rater_name", "Rater Name", choices = "me", selected = "me")
      ),
      uiOutput("group_column_ui"),
      uiOutput("subgroup_value_ui"),
      fileInput("file", "Upload CSV File", accept = c(".csv")),
      conditionalPanel(
        condition = "output.showDownloadButton",
        downloadButton("download_data", "Download Data")
      )
    ),

    mainPanel(
      conditionalPanel(
        condition = "output.fileUploaded",
        # fluidRow(
        #   column(6, tableOutput("results")),
        #   column(6, tableOutput("required_test_items"))
        # ),
        tableOutput("results"),
        actionButton("start_end_button", "Start"),
        uiOutput("text_display_ui"),
        actionButton("yes_button", "Yes", disabled = TRUE),
        actionButton("no_button", "No", disabled = TRUE),
        textOutput("progress_message"),
        textOutput("validation_message")  # Ensure this is included
      ),
      conditionalPanel(
        condition="false",
        tableOutput("required_test_items")
      )
    )
  )
)
