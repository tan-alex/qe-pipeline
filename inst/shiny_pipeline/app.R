library(shiny)
library(DT)
library(shinydashboard)
library(readr)
library(readxl)
library(writexl)

ui <- dashboardPage(
  dashboardHeader(title = "QEPipeline"),

  dashboardSidebar(
    sidebarMenu(
      menuItem("Generate Regexes", tabName = "generate", icon = icon("code")),
      menuItem("Apply Regexes", tabName = "apply", icon = icon("check"))
    )
  ),

  dashboardBody(
    tags$head(
      tags$style(HTML("
        .shiny-notification {
          position: fixed;
          top: 10%;
          left: 50%;
          transform: translateX(-50%);
        }
      "))
    ),
    tabItems(
      # First tab - Generate Regexes
      tabItem(tabName = "generate",
              fluidRow(
                box(width = 12, title = "Data Input",
                    fileInput("dataFile", "Upload Data CSV File", accept = c(".csv")),
                    textInput("textColumn", "Text Column Name"),
                    fileInput("codebookFile", "Upload Codebook (XLSX with 'code' and 'definition' columns)",
                              accept = c(".xlsx")),
                    textAreaInput("context", "Additional Context (Optional)",
                                  height = "100px"),
                    numericInput("regexCount", "Number of Regexes per Code",
                                 value = 3, min = 1, max = 10),
                    numericInput("temperature", "GPT Temperature",
                                 value = 0.7, min = 0, max = 1, step = 0.1),
                    textInput("outputRegexFile", "Output Regex File Name",
                              value = "regex_list.xlsx"),
                    actionButton("generateButton", "Generate Regexes",
                                 class = "btn-primary")
                )
              ),
              fluidRow(
                box(width = 12,
                    verbatimTextOutput("generateStatus")
                )
              )
      ),

      # Second tab - Apply Regexes
      tabItem(tabName = "apply",
              fluidRow(
                box(width = 12, title = "Data Input",
                    fileInput("applyDataFile", "Upload Data CSV File", accept = c(".csv")),
                    textInput("applyTextColumn", "Text Column Name"),
                    fileInput("regexFile", "Upload Regex List (XLSX with 'code' and 'regex' columns)",
                              accept = c(".xlsx")),
                    textInput("outputCodedFile", "Output Coded File Name",
                              value = "coded_data.xlsx"),
                    actionButton("applyButton", "Apply Regexes",
                                 class = "btn-primary")
                )
              ),
              fluidRow(
                box(width = 12,
                    verbatimTextOutput("applyStatus"),
                    DTOutput("baseRatesTable")
                )
              )
      )
    )
  )
)

server <- function(input, output, session) {

  # Generate Regexes Tab
  observeEvent(input$generateButton, {
    req(input$dataFile, input$codebookFile, input$textColumn)

    withProgress(message = 'Generating regexes...', value = 0, {
      output$generateStatus <- renderText({
        withCallingHandlers(
          tryCatch({
            # Call draft_regexes with provided inputs
            result <- draft_regexes(
              file_path = input$dataFile$datapath,
              text_column = input$textColumn,
              codebook_file = input$codebookFile$datapath,
              dictionary_file = input$outputRegexFile,
              desired_regex_count = input$regexCount,
              context = input$context,
              temperature = input$temperature
            )
            "Regex generation completed successfully! Check the output file."
          }, error = function(e) {
            paste("Error:", e$message)
          }), message = function(m) {
            message(m$message)
          }
        )
      })
    })
  })

  # Apply Regexes Tab
  observeEvent(input$applyButton, {
    req(input$applyDataFile, input$regexFile, input$applyTextColumn)

    withProgress(message = 'Applying regexes...', value = 0, {
      result <- tryCatch({
        coded_data <- apply_regexes(
          file_path = input$applyDataFile$datapath,
          text_column = input$applyTextColumn,
          dictionary_file = input$regexFile$datapath,
          output_file = input$outputCodedFile
        )

        # Calculate and display base rates
        regex_df <- readxl::read_excel(input$regexFile$datapath)
        codes <- unique(regex_df$code)
        base_rates <- sapply(codes, function(code) mean(coded_data[[code]], na.rm = TRUE))
        base_rates_df <- data.frame(
          Code = names(base_rates),
          Base_Rate = round(base_rates * 100, 2)
        )

        output$baseRatesTable <- renderDT({
          datatable(base_rates_df,
                    options = list(pageLength = 10),
                    rownames = FALSE)
        })

        output$applyStatus <- renderText({
          "Regex application completed successfully! Check the output file."
        })

      }, error = function(e) {
        output$applyStatus <- renderText({
          paste("Error:", e$message)
        })
        output$baseRatesTable <- renderDT(NULL)
      })
    })
  })
}

shinyApp(ui = ui, server = server)
