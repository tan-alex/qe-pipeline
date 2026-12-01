library(shiny)
library(shinyjs)

server <- function(input, output, session) {
  data <- reactiveVal(NULL)
  modified_data <- reactiveVal(NULL)

  rv <- reactiveValues(
    samples = NULL,
    current_sample = NULL,
    current_index = 1,
    validation_failed = FALSE,
    rated_count = 0,
    started = FALSE,
    data_modified = FALSE
  )

  observeEvent(input$file, {
    req(input$file)
    df <- read.csv(input$file$datapath)
    df$rowid <- seq_len(nrow(df))  # Add rowid column
    data(df)
    modified_data(df)  # Create a copy of the uploaded data
  })

  output$text_column_ui <- renderUI({
    req(data())
    selectInput("text_column", "Select Text Column", choices = names(data()))
  })

  output$binary_column_ui <- renderUI({
    req(data())
    binary_columns <- names(data())[sapply(data(), function(col) all(col %in% c(0, 1)))]
    selectInput("binary_column", "Select Binary Column", choices = binary_columns)
  })

  observeEvent(input$binary_column, {
    req(data())
    updateRaterNamesAndBaseRate()
  })

  observeEvent(input$rater_name, {
    req(modified_data())
    addRaterColumnIfNeeded()
  })

  observe({
    req(modified_data(), input$text_column, input$binary_column, input$rater_name)
    generateSamples()
  })

  observeEvent(input$start_end_button, {
    toggleValidation()
  })

  output$text_display_ui <- renderUI({
    req(rv$started, rv$current_sample)
    tags$div(
      style = "border: 1px solid #ccc; padding: 10px; margin-bottom: 10px;",
      textOutput("current_text")
    )
  })

  output$current_text <- renderText({
    req(rv$current_sample)
    rv$current_sample$text
  })

  observeEvent(input$yes_button, {
    handleRating(1)
  })

  observeEvent(input$no_button, {
    handleRating(0)
  })

  output$validation_message <- renderText({
    if (rv$validation_failed) {
      print("failed messaged")
      return("Validation Failed.")
    } else if (rv$rated_count == n_total()) {
      return("Congratulations, validation passed!")
    } else if (!rv$started && rv$rated_count < n_total()) {
      return("More items should be rated.")
    } else {
      print("message emptied")
      return("")
    }
  })

  output$progress_message <- renderText({
    paste("Rated:", rv$rated_count, "/", n_total())
  })

  output$fileUploaded <- reactive({
    !is.null(input$file)
  })

  outputOptions(output, "fileUploaded", suspendWhenHidden = FALSE)

  output$showDownloadButton <- reactive({
    rv$data_modified  # Show the button if data is modified
  })
  outputOptions(output, "showDownloadButton", suspendWhenHidden = FALSE)

  output$download_data <- downloadHandler(
    filename = function() {
      paste("modified_data-", Sys.Date(), ".csv", sep = "")
    },
    content = function(file) {
      write.csv(modified_data(), file, row.names = FALSE)
    }
  )

  # Helper functions
  updateRaterNamesAndBaseRate <- function() {
    code_name <- input$binary_column
    column_names <- names(data())
    rater_names <- c("me")
    for (col in column_names) {
      if (startsWith(col, paste0(code_name, "_"))) {
        rater_names <- c(rater_names, sub(paste0(code_name, "_"), "", col))
      }
    }
    updateSelectInput(session, "rater_name", choices = rater_names, selected = "me")

    selected_column <- data()[[code_name]]
    base_rate <- mean(selected_column, na.rm = TRUE)
    updateNumericInput(session, "base_rate", value = round(base_rate, 4))
  }

  addRaterColumnIfNeeded <- function() {
    code_name <- input$binary_column
    rater_name <- input$rater_name
    column_name <- paste0(code_name, "_", rater_name)
    if (!column_name %in% names(modified_data())) {
      df <- modified_data()
      df[[column_name]] <- NA
      modified_data(df)
      rv$data_modified <- TRUE  # Set the flag
    }
  }

  generateSamples <- function() {
    text_data <- modified_data()[[input$text_column]]
    code_data <- modified_data()[[input$binary_column]]
    rater_column <- paste0(input$binary_column, "_", input$rater_name)

    if (!rater_column %in% names(modified_data())) {
      df <- modified_data()
      df[[rater_column]] <- NA
      modified_data(df)
    }

    pos_indices <- which(code_data == 1 & is.na(modified_data()[[rater_column]]))
    neg_indices <- which(code_data == 0 & is.na(modified_data()[[rater_column]]))

    if (length(pos_indices) < n_pos()) {
      pos_samples <- pos_indices
    } else {
      pos_samples <- sample(pos_indices, n_pos(), replace = FALSE)
    }

    if (length(neg_indices) < n_neg()) {
      neg_samples <- neg_indices
    } else {
      neg_samples <- sample(neg_indices, n_neg(), replace = FALSE)
    }

    all_samples <- data.frame(
      rowid = c(pos_samples, neg_samples),
      text = text_data[c(pos_samples, neg_samples)],
      code = c(rep(1, length(pos_samples)), rep(0, length(neg_samples)))
    )
    rv$samples <- all_samples[sample(nrow(all_samples)), ]
    rv$current_index <- 1
    #rv$validation_failed <- FALSE

    if (nrow(rv$samples) > 0) {
      rv$current_sample <- rv$samples[1, ]
    } else {
      rv$current_sample <- NULL
    }
  }

  toggleValidation <- function() {
    print(paste0("start_end:",rv$started))
    if (!rv$started) {
      rv$started <- TRUE

      updateActionButton(session, "start_end_button", label = "End")
      shinyjs::disable("text_column_ui")
      shinyjs::disable("binary_column_ui")
      enable("yes_button")
      enable("no_button")
      disable("sidebar")
      if (rv$validation_failed) {
        generateSamples()  # Re-run the sampling logic to get new samples
        rv$rated_count <- 0
        rv$validation_failed <- FALSE
      }
      rv$current_sample <- rv$samples[rv$current_index, ]
    } else {
      rv$started <- FALSE
      updateActionButton(session, "start_end_button", label = "Start")
      shinyjs::enable("text_column_ui")
      shinyjs::enable("binary_column_ui")
      disable("yes_button")
      disable("no_button")
      enable("sidebar")
      rv$current_sample <- NULL
    }
  }
  handleValidationFailure <- function() {
    rv$validation_failed <- TRUE
    rv$started <- FALSE
    disable("yes_button")
    disable("no_button")
    updateActionButton(session, "start_end_button", label = "Start")
    shinyjs::enable("text_column_ui")
    shinyjs::enable("binary_column_ui")
    enable("sidebar")
    rv$current_sample <- NULL  # Clear current sample text

  }
  handleRating <- function(rating) {
    req(rv$current_sample)
    rater_column <- paste0(input$binary_column, "_", input$rater_name)
    print(paste("Current sample code:", rv$current_sample$code))
    print(paste("Rating given:", rating))
    if (!is.na(rv$current_sample$code) && rv$current_sample$code == rating) {
      rv$rated_count <- rv$rated_count + 1
      df <- modified_data()
      df[[rater_column]][df$rowid == rv$current_sample$rowid] <- rating
      modified_data(df)
      rv$data_modified <- TRUE  # Set the flag
      if (rv$current_index < nrow(rv$samples)) {
        rv$current_index <- rv$current_index + 1
        rv$current_sample <- rv$samples[rv$current_index, ]
      } else {
        rv$current_sample <- NULL
        disable("yes_button")
        disable("no_button")
        updateActionButton(session, "start_end_button", label = "Start")
        shinyjs::enable("text_column_ui")
        shinyjs::enable("binary_column_ui")
        enable("sidebar")
      }
    } else {
      print("Validation failed")
      handleValidationFailure()
    }
  }

  n_pos <- reactive({
    ceiling(log(0.05) / log(1 - input$FDR))
  })

  n_neg <- reactive({
    ceiling(log(0.05) / log(1 - input$FOR))
  })

  n_total <- reactive({
    n_pos() + n_neg()
  })

  results <- reactive({
    qestats::derive(list(b1 = input$base_rate, FDR = input$FDR, FOR = input$FOR))
  })

  output$results <- renderTable({
    data.frame(
      Metric = c("Precision", "Recall", "Accuracy", "Kappa"),
      Value = c(results()$precision,
                results()$recall,
                results()$accuracy,
                results()$kappa)
    )
  })

  output$required_test_items <- renderTable({
    data.frame(
      Item = c("n_pos", "n_neg", "n_total"),
      Value = c(n_pos(), n_neg(), n_total())
    )
  })
}
