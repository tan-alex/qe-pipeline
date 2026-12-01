# run by shiny::runApp(system.file("shiny", package = "QEPipeline"))
library(shiny)
library(QEPipeline)  # Make sure your package is installed
library(readr)
library(dplyr)

ui <- fluidPage(
  titlePanel("QE-Pipeline Shiny App"),
  sidebarLayout(
    sidebarPanel(
      # API key input section
      textInput("apiKey", "Enter API Key", value = ""),
      actionButton("setApiKey", "Set API Key"),
      hr(),

      radioButtons("structured", "Do you have structured data?",
                   choices = c("Yes", "No"), selected = "No"),

      # Conditional UI for structured data
      conditionalPanel(
        condition = "input.structured == 'Yes'",
        fileInput("structuredFile", "Upload Structured Data File (CSV)", accept = c(".csv"))
      ),

      # Conditional UI for unstructured data
      conditionalPanel(
        condition = "input.structured == 'No'",
        textInput("dirPath", "Enter Directory Path", value = ""),
        textInput("delimiter", "Delimiter", value = " – "),
        numericInput("headerSize", "Header Size (Number of lines to skip)", value = 1, min = 0),
        actionButton("parse", "Parse Unstructured Data")
      ),

      hr(),
      # Context section: choose between manual entry or file path for contextify
      radioButtons("contextSource", "Context Source",
                   choices = c("Type context manually" = "manual",
                               "Provide file path for contextify" = "file"),
                   selected = "manual"),
      conditionalPanel(
        condition = "input.contextSource == 'manual'",
        textAreaInput("contextManual", "Enter Context", value = "", rows = 3)
      ),
      conditionalPanel(
        condition = "input.contextSource == 'file'",
        textInput("contextFilePath", "Enter Contextify File Path", value = "")
      ),

      hr(),
      # Codebook section using brainstorm_codes
      actionButton("draftCodebook", "Draft Codebook"),
      textAreaInput("codebookInput", "Review/Edit Codebook (format: Code: Definition)", value = "", rows = 5),

      hr(),
      # Existing Regexes section
      actionButton("brainstormRegexes", "Brainstorm Regexes"),
      textAreaInput("regexesInput", "Review/Edit Regexes (TXT format)", value = "", rows = 5),

      hr(),
      # Output file path for coded data
      textInput("outputFile", "Output File Path for Coded Data", value = ""),
      actionButton("applyRegexes", "Apply Regexes")
    ),
    mainPanel(
      tabsetPanel(
        tabPanel("Parsed Data", tableOutput("parsedDataTable")),
        tabPanel("Coded Data", tableOutput("codedDataTable"))
      )
    )
  )
)

server <- function(input, output, session) {
  # Set API key when user clicks the button
  observeEvent(input$setApiKey, {
    req(input$apiKey)
    QEPipeline::set_api_key(input$apiKey)
    showNotification("API Key set successfully!", type = "message")
  })

  # Reactive value to store parsed data
  parsedData <- reactiveVal(NULL)

  # For unstructured data: Parse files when "Parse Unstructured Data" button is clicked
  observeEvent(input$parse, {
    req(input$dirPath)
    tempFile <- tempfile(fileext = ".csv")
    QEPipeline::process_files(input$dirPath, tempFile,
                              delimiter = input$delimiter,
                              header_size = input$headerSize)
    df <- readr::read_csv(tempFile)
    parsedData(df)
  })

  # For structured data: Use the uploaded CSV file
  observeEvent(input$structuredFile, {
    req(input$structuredFile)
    df <- readr::read_csv(input$structuredFile$datapath)
    parsedData(df)
  })

  output$parsedDataTable <- renderTable({
    req(parsedData())
    parsedData()
  })

  # Reactive expression to obtain context either manually or via contextify file path
  contextValue <- reactive({
    if (input$contextSource == "manual") {
      req(input$contextManual)
      input$contextManual
    } else {
      req(input$contextFilePath)
      QEPipeline::contextify(input$contextFilePath)
    }
  })

  # Draft codebook when the user clicks the button using brainstorm_codes function
  codebook <- eventReactive(input$draftCodebook, {
    req(parsedData())
    tempFile <- tempfile(fileext = ".csv")
    readr::write_csv(parsedData(), tempFile)
    cb <- QEPipeline::brainstorm_codes(tempFile, "Text", contextValue())
    # Format the codebook as plain text using dput output so that both codes and definitions are visible
    formatted <- paste(capture.output(dput(cb)), collapse = "\n")
    formatted
  })

  observeEvent(input$draftCodebook, {
    updateTextAreaInput(session, "codebookInput", value = codebook())
  })

  # Brainstorm regexes when the user clicks the button (using plain text output)
  regexes <- eventReactive(input$brainstormRegexes, {
    req(parsedData())
    req(input$codebookInput)
    # Convert the edited codebook text back to an R object
    codes_obj <- tryCatch({
      eval(parse(text = input$codebookInput))
    }, error = function(e) {
      stop("Error evaluating codebook input: ", e$message)
    })
    # Create a vector of codes from the names of the codebook
    codes_vector <- names(codes_obj)
    print("Codes vector:")
    print(codes_vector)

    tempFile <- tempfile(fileext = ".csv")
    readr::write_csv(parsedData(), tempFile)
    print(paste("Parsed data CSV saved to:", tempFile))

    codesFile <- tempfile(fileext = ".txt")
    writeLines(codes_vector, codesFile)
    print(paste("Codes file saved to:", codesFile))

    result <- QEPipeline::draft_regexes(tempFile, "Text", codesFile)
    print("Draft regexes result (raw):")
    print(result)

    formatted <- paste(capture.output(dput(result)), collapse = "\n")
    print("Formatted regexes:")
    print(formatted)
    return(formatted)
  })

  observeEvent(input$brainstormRegexes, {
    updateTextAreaInput(session, "regexesInput", value = regexes())
  })

  # Apply regexes when the user clicks the button using a plain text dictionary
  codedData <- eventReactive(input$applyRegexes, {
    req(parsedData())
    req(input$regexesInput)
    req(input$outputFile)
    tempFile <- tempfile(fileext = ".csv")
    readr::write_csv(parsedData(), tempFile)

    regexFile <- tempfile(fileext = ".txt")
    write(input$regexesInput, file = regexFile)
    print(paste("Regex dictionary (plain text) saved to:", regexFile))

    QEPipeline::apply_regexes(tempFile, "Text", dictionary_file = regexFile, output_file = input$outputFile)
    readr::read_csv(input$outputFile)
  })

  output$codedDataTable <- renderTable({
    req(codedData())
    codedData()
  })
}

shinyApp(ui, server)
