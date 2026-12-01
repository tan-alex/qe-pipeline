validation_ui <- function(id) {
  ns <- NS(id)
  sidebarLayout(
    sidebarPanel(
      id = ns("sidebar"),
      conditionalPanel(
        condition = "false",
        ns = ns,
        numericInput(ns("base_rate"), "Base Rate:", min = 0, max = 1, value = 0.1)
      ),
      conditionalPanel(
        condition = "output.fileUploaded",
        ns = ns,
        sliderInput(ns("FDR"), "False Discovery Rate (FDR):", min = 0, max = 0.2, value = 0.05),
        sliderInput(ns("FOR"), "False Omission Rate (FOR):", min = 0, max = 0.2, value = 0.05)
      ),
      uiOutput(ns("text_column_ui")),
      uiOutput(ns("binary_column_ui")),
      conditionalPanel(
        condition = "output.fileUploaded",
        ns = ns,
        selectInput(ns("rater_name"), "Rater Name", choices = "me", selected = "me")
      ),
      uiOutput(ns("group_column_ui")),
      uiOutput(ns("subgroup_value_ui")),
      fileInput(ns("file"), "Upload CSV File", accept = ".csv"),
      conditionalPanel(
        condition = "output.showDownloadButton",
        ns = ns,
        downloadButton(ns("download_data"), "Download Data")
      )
    ),
    mainPanel(
      conditionalPanel(
        condition = "output.fileUploaded",
        ns = ns,
        tableOutput(ns("results")),
        actionButton(ns("start_end_button"), "Start"),
        uiOutput(ns("text_display_ui")),
        actionButton(ns("yes_button"), "Yes", disabled = TRUE),
        actionButton(ns("no_button"), "No", disabled = TRUE),
        textOutput(ns("progress_message")),
        textOutput(ns("validation_message"))
      )
    )
  )
}

validation_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    data <- reactiveVal(NULL)
    modified_data <- reactiveVal(NULL)

    rv <- reactiveValues(
      samples = NULL,
      current_sample = NULL,
      current_index = 1,
      validation_failed = FALSE,
      rated_count = 0,
      n_pos_rated = 0,  # Add n_pos_rated
      n_neg_rated = 0,  # Add n_neg_rated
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
      selectInput(ns("text_column"), "Select Text Column", choices = names(data()))
    })

    output$binary_column_ui <- renderUI({
      req(data())
      binary_columns <- names(data())[sapply(data(), function(col) all(col %in% c(0, 1)))]
      selectInput(ns("binary_column"), "Select Code Column", choices = binary_columns)
    })
    # UI for selecting group column
    output$group_column_ui <- renderUI({
      req(data())
      group_columns <- c("", names(data()))
      selectInput(ns("group_column"), "Select group column", choices = group_columns, selected = "")
    })

    # UI for selecting subgroup value
    output$subgroup_value_ui <- renderUI({
      req(input$group_column)
      if (input$group_column == "") {
        return(NULL)
      }
      subgroup_values <- c("", unique(data()[[input$group_column]]))
      selectInput(ns("subgroup_value"), "Select subgroup value", choices = subgroup_values, selected = "")
    })
    observeEvent(input$binary_column, {
      req(data())
      updateRaterNamesAndBaseRate()
      rv$rated_count <- 0  # Reset rated_count to 0
      rv$n_pos_rated <- 0  # Reset n_pos_rated to 0
      rv$n_neg_rated <- 0  # Reset n_neg_rated to 0
      generateSamples()  # Generate new samples
    })
    # Observe event for group column selection
    observeEvent(input$group_column, {
      updateSelectInput(session, "subgroup_value", choices = c("", unique(data()[[input$group_column]])))
    })

    # Observe event for subgroup value selection
    observeEvent(input$subgroup_value, {
      req(input$group_column)
      updateSelectInput(session, "subgroup_value", choices = c("", unique(data()[[input$group_column]])), selected = input$subgroup_value)
      updateRaterNamesAndBaseRate()
      rv$rated_count <- 0
      rv$n_pos_rated <- 0  # Reset n_pos_rated to 0
      rv$n_neg_rated <- 0  # Reset n_neg_rated to 0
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
        textOutput(ns("current_text"))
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
        return("Validation Failed.")
      } else if (rv$rated_count == n_total()) {
        return("Congratulations, validation passed!")
      } else if (!rv$started && rv$rated_count < n_total()) {
        return("More items should be rated.")
      } else {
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
      if (input$group_column != "" && input$subgroup_value != "") {
        subgroup_data <- data()[data()[[input$group_column]] == input$subgroup_value, ]
        base_rate <- mean(subgroup_data[[code_name]], na.rm = TRUE)
      } else {
        base_rate <- mean(selected_column, na.rm = TRUE)
      }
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

      if (!is.null(input$group_column) && input$group_column != "" && !is.null(input$subgroup_value) && input$subgroup_value != "") {
        subgroup_data <- modified_data()[modified_data()[[input$group_column]] == input$subgroup_value, ]
        text_data <- subgroup_data[[input$text_column]]
        code_data <- subgroup_data[[input$binary_column]]
      } else {
        subgroup_data <- modified_data()
      }

      pos_indices <- which(code_data == 1 & is.na(subgroup_data[[rater_column]]))
      neg_indices <- which(code_data == 0 & is.na(subgroup_data[[rater_column]]))

      remaining_pos <- n_pos() - rv$n_pos_rated
      remaining_neg <- n_neg() - rv$n_neg_rated

      if (length(pos_indices) < remaining_pos) {
        pos_samples <- pos_indices
      } else {
        pos_samples <- sample(pos_indices, remaining_pos, replace = FALSE)
      }

      if (length(neg_indices) < remaining_neg) {
        neg_samples <- neg_indices
      } else {
        neg_samples <- sample(neg_indices, remaining_neg, replace = FALSE)
      }

      if (length(pos_samples) == 0 && length(neg_samples) == 0) {
        rv$samples <- data.frame(rowid = integer(0), text = character(0), code = integer(0))
      } else {
        all_samples <- data.frame(
          rowid = c(pos_samples, neg_samples),
          text = text_data[c(pos_samples, neg_samples)],
          code = c(rep(1, length(pos_samples)), rep(0, length(neg_samples)))
        )
        rv$samples <- all_samples[sample(nrow(all_samples)), ]
      }

      rv$current_index <- 1

      if (nrow(rv$samples) > 0) {
        rv$current_sample <- rv$samples[1, ]
      } else {
        rv$current_sample <- NULL
      }
    }

    toggleValidation <- function() {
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
          rv$n_pos_rated <- 0  # Reset n_pos_rated to 0
          rv$n_neg_rated <- 0  # Reset n_neg_rated to 0ƒ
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
      if (!is.na(rv$current_sample$code) && rv$current_sample$code == rating) {
        rv$rated_count <- rv$rated_count + 1
        if (rating == 1) {
          rv$n_pos_rated <- rv$n_pos_rated + 1  # Increment n_pos_rated
        } else {
          rv$n_neg_rated <- rv$n_neg_rated + 1  # Increment n_neg_rated
        }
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
      derive(list(b1 = input$base_rate, FDR = input$FDR, FOR = input$FOR))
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
  })
}
