generate_ui <- function(id) {
  ns <- NS(id)
  tagList(
    fluidRow(
      box(width = 12, title = "Data Input",
          fileInput(ns("data_file"), "Upload Data CSV File", accept = ".csv"),
          textInput(ns("text_column"), "Text Column Name"),
          fileInput(ns("codebook_file"), "Upload Codebook (XLSX with 'code' and 'definition' columns)",
                    accept = ".xlsx"),
          textAreaInput(ns("context"), "Additional Context (Optional)", height = "100px"),
          numericInput(ns("regex_count"), "Number of Regexes per Code", value = 3, min = 1, max = 10),
          numericInput(ns("temperature"), "GPT Temperature", value = 0.7, min = 0, max = 1, step = 0.1),
          actionButton(ns("go"), "Generate Regexes", class = "btn-primary")
      )
    ),
    fluidRow(
      box(width = 12,
          verbatimTextOutput(ns("status")),
          hidden(downloadButton(ns("download"), "Download Regex List"))
      )
    )
  )
}

generate_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    out_file <- file.path(tempdir(), "regex_list.xlsx")
    status <- reactiveVal("")
    output$status <- renderText(status())

    observeEvent(input$go, {
      req(input$data_file, input$codebook_file, input$text_column)
      withProgress(message = "Generating regexes...", {
        tryCatch({
          draft_regexes(
            file_path = input$data_file$datapath,
            text_column = input$text_column,
            codebook_file = input$codebook_file$datapath,
            dictionary_file = out_file,
            desired_regex_count = input$regex_count,
            context = input$context,
            temperature = input$temperature
          )
          status("Regexes generated.")
          shinyjs::show("download")
        }, error = function(e) {
          status(paste("Error:", e$message))
        })
      })
    })

    output$download <- downloadHandler(
      filename = "regex_list.xlsx",
      content = function(file) file.copy(out_file, file)
    )
  })
}

apply_ui <- function(id) {
  ns <- NS(id)
  tagList(
    fluidRow(
      box(width = 12, title = "Data Input",
          fileInput(ns("data_file"), "Upload Data CSV File", accept = ".csv"),
          textInput(ns("text_column"), "Text Column Name"),
          fileInput(ns("regex_file"), "Upload Regex List (XLSX with 'code' and 'regex' columns)",
                    accept = ".xlsx"),
          actionButton(ns("go"), "Apply Regexes", class = "btn-primary")
      )
    ),
    fluidRow(
      box(width = 12,
          verbatimTextOutput(ns("status")),
          DTOutput(ns("base_rates")),
          hidden(downloadButton(ns("download"), "Download Coded Data"))
      )
    )
  )
}

apply_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    out_file <- file.path(tempdir(), "coded_data.xlsx")
    status <- reactiveVal("")
    rates <- reactiveVal(NULL)
    output$status <- renderText(status())
    output$base_rates <- renderDT({
      req(rates())
      datatable(rates(), options = list(pageLength = 10), rownames = FALSE)
    })

    observeEvent(input$go, {
      req(input$data_file, input$regex_file, input$text_column)
      withProgress(message = "Applying regexes...", {
        tryCatch({
          coded <- apply_regexes(
            file_path = input$data_file$datapath,
            text_column = input$text_column,
            dictionary_file = input$regex_file$datapath,
            output_file = out_file
          )
          codes <- unique(readxl::read_excel(input$regex_file$datapath)$code)
          rates(data.frame(
            Code = codes,
            Base_Rate = round(sapply(codes, function(code) mean(coded[[code]], na.rm = TRUE)) * 100, 2)
          ))
          status("Regexes applied.")
          shinyjs::show("download")
        }, error = function(e) {
          rates(NULL)
          status(paste("Error:", e$message))
        })
      })
    })

    output$download <- downloadHandler(
      filename = "coded_data.xlsx",
      content = function(file) file.copy(out_file, file)
    )
  })
}
