library(shiny)
library(shinyjs)

ui <- fluidPage(
  useShinyjs(),  # Initialize shinyjs
  titlePanel("Perfect Sampling Calculator"),

  tags$head(
    tags$link(rel = "stylesheet", type = "text/css", href = "styles.css")
  ),

  sidebarLayout(
    sidebarPanel(
      id = "sidebar",
      conditionalPanel(
        #condition = "output.fileUploaded",
        condition = "true",
        #numericInput("base_rate", "Base Rate:", min = 0, max = 1, value = 0.1),
        sliderInput("base_rate","Base Rate:",min=0.001,max=0.45,value=0.1),
        sliderInput("FDR", "False Discovery Rate (FDR):", min = 0, max = 0.2, value = 0.05),
        sliderInput("FOR", "False Omission Rate (FOR):", min = 0, max = 0.2, value = 0.05)
      ),
      conditionalPanel(
        condition = "false",
        uiOutput("text_column_ui"),
        uiOutput("binary_column_ui")
      ),
      conditionalPanel(
        #condition = "output.fileUploaded",
        condition = "false",
        selectInput("rater_name", "Rater Name", choices = "me", selected = "me")
      ),
      # fileInput("file", "Upload CSV File", accept = c(".csv")),
      conditionalPanel(
        #condition = "output.showDownloadButton",
        condition = "false",
        downloadButton("download_data", "Download Data")
      )
    ),

    mainPanel(
      conditionalPanel(
        #condition = "output.fileUploaded",
        condition = "true",
        fluidRow(
          column(6, tableOutput("results")),
          column(6, tableOutput("required_test_items"))
        ),
      ),
      conditionalPanel(
        condition="false",
        actionButton("start_end_button", "Start"),
        uiOutput("text_display_ui"),
        actionButton("yes_button", "Yes", disabled = TRUE),
        actionButton("no_button", "No", disabled = TRUE),
        textOutput("progress_message"),
        textOutput("validation_message")  # Ensure this is included
      )
    )
  )
)
