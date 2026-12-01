plausible_ui <- function(id) {
  ns <- NS(id)
  sidebarLayout(
    sidebarPanel(
      fileInput(ns("file"), "Upload CSV File", accept = ".csv"),
      uiOutput(ns("text_column_ui")),
      uiOutput(ns("code_column_ui")),
      uiOutput(ns("rater_name_ui")),
      uiOutput(ns("group_column_ui")),
      uiOutput(ns("subgroup_value_ui")),
      textOutput(ns("subgroup_info")),
      hidden(downloadButton(ns("download_data"), "Download"))
    ),
    mainPanel(
      uiOutput(ns("text_sample_ui")),
      hidden(uiOutput(ns("rating_ui"))),
      div(class = "grey-out-columns", tableOutput(ns("metrics_table"))),
      hidden(checkboxGroupInput(ns("show_rows"), "Show Rows",
                                choices = c("precision", "recall", "accuracy", "FDR", "FOR", "kappa"),
                                selected = "kappa",
                                inline = TRUE)),
      tableOutput(ns("contingency_table"))
    )
  )
}

plausible_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    # Reactive expression to read the uploaded CSV file
    data <- reactive({
      req(input$file)
      df <- read.csv(input$file$datapath)
      df$row_number <- seq_len(nrow(df))  # Add row number column
      df
    })

    # Initialize modified data with additional columns
    modified_data <- reactiveVal(NULL)

    # Initialize modified_data when data is uploaded
    observe({
      req(data())
      modified_data(data())  # This is the critical line
    })

    # Reactive value to store rater names for each code
    rater_names <- reactiveVal(list())

    # UI for selecting text column
    output$text_column_ui <- renderUI({
      req(data())
      text_columns <- names(data())[sapply(data(), is.character)]
      selectInput(ns("text_column"), "Select text column", choices = text_columns, selected = text_columns[1])
    })

    # UI for selecting binary code column
    output$code_column_ui <- renderUI({
      req(data())
      binary_columns <- names(data())[sapply(data(), function(col) all(col %in% c(0, 1,NA)))]
      selectInput(ns("code_column"), "Select code", choices = binary_columns, selected = NULL)
    })

    # UI for rater name
    output$rater_name_ui <- renderUI({
      req(input$code_column)
      current_code <- input$code_column

      # Get existing raters
      existing_raters <- names(data()) %>%
        grep(paste0("^", current_code, "_"), ., value = TRUE) %>%
        sub(paste0("^", current_code, "_"), "", .)

      # Get stored rater names for the current code
      stored_raters <- rater_names()[[current_code]]

      # Combine existing and stored rater names
      all_raters <- unique(c("me", existing_raters, stored_raters))

      # Create selectizeInput with free-text entry
      selectizeInput(ns("rater_name"), "Rater name",
                     choices = all_raters,
                     selected = "me",
                     options = list(
                       create = TRUE,  # Allow new entries
                       placeholder = "Enter rater name",
                       onInitialize = I('function() { this.setValue("me"); }')
                     ))
    })

    # Observe event to update rater names when a new rater is added
    observeEvent(input$rater_name, {
      req(input$code_column, input$rater_name)
      current_code <- input$code_column
      new_rater <- input$rater_name

      # Update stored rater names for the current code
      stored_raters <- rater_names()
      stored_raters[[current_code]] <- unique(c(stored_raters[[current_code]], new_rater))
      rater_names(stored_raters)
    })

    # Helper function to clean rater names
    clean_rater_name <- function(name) {
      if (is.null(name) || name == "") {
        return("me")
      }
      # Replace spaces with underscores and trim whitespace
      name <- gsub("\\s+", "_", trimws(name))
      return(name)
    }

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

    # Reactive value to store the current text sample
    text_sample <- reactiveVal(NULL)

    # Reactive value to store the current row number
    current_row_number <- reactiveVal(NULL)

    # Observe event to update the text sample when the Start button is clicked
    observeEvent(input$start_end_button, {
      if (input$start_end_button %% 2 == 1) {
        # Start button pressed
        req(input$code_column, input$rater_name, modified_data)
        # Clean the rater name
        clean_name <- clean_rater_name(input$rater_name)

        # Rest of the sampling logic...
        rating_col <- paste0(input$code_column, "_", clean_name)

        df <- modified_data()

        if(!rating_col %in% names(df)){
          df[[rating_col]] <- NA
          modified_data(df)
        }

        # Filter for valid rows
        valid_rows <- df %>%
          filter(!is.na(.data[[input$code_column]]),  # Code column is not NA
                 is.na(.data[[rating_col]]))          # Rating column is NA

        # Check if there are any valid rows left
        if (nrow(valid_rows) == 0) {
          showNotification("No more items to rate!", type = "message")
          return()
        }

        # Sample from valid rows
        sampled_row <- valid_rows %>%
          sample_n(1)

        # Update reactive values
        text_sample(sampled_row[[input$text_column]])
        current_row_number(sampled_row$row_number)

        # Disable sidebar controls
        shinyjs::disable("file")
        shinyjs::disable("text_column_ui")
        shinyjs::disable("code_column_ui")
        shinyjs::disable("rater_name_ui")
        shinyjs::disable("group_column_ui")
        shinyjs::disable("subgroup_value_ui")

        # Show the rating UI
        shinyjs::show("rating_ui")

        # Change button label to "End"
        updateActionButton(session, "start_end_button", label = "End")
      } else {
        # End button pressed
        # Enable sidebar controls
        shinyjs::enable("file")
        shinyjs::enable("text_column_ui")
        shinyjs::enable("code_column_ui")
        shinyjs::enable("rater_name_ui")
        shinyjs::enable("group_column_ui")
        shinyjs::enable("subgroup_value_ui")

        # Clear text sample
        text_sample(NULL)
        current_row_number(NULL)

        # Hide the rating UI
        shinyjs::hide("rating_ui")

        # Change button label to "Start"
        updateActionButton(session, "start_end_button", label = "Start")
      }
    })
    # Render the current text sample
    output$text_sample <- renderText({
      req(text_sample())
      text_sample()
    })

    # UI for rating the text sample
    output$text_sample_ui <- renderUI({
      req(input$text_column, input$code_column)
      tagList(
        div(style = "display: flex; align-items: center;",
            actionButton(ns("start_end_button"), "Start"),
            span(textOutput(ns("rated_items_count")), class = "rated-items-count")
        )
      )
    })

    output$rating_ui <- renderUI({
      tagList(
        div(class = "text-box", textOutput(ns("text_sample"))),
        actionButton(ns("yes_button"), "Yes", disabled = is.null(text_sample())),
        actionButton(ns("no_button"), "No", disabled = is.null(text_sample()))
      )
    })

    # Observe event for Yes button
    observeEvent(input$yes_button, {
      req(text_sample(), input$code_column, current_row_number(), input$rater_name)
      clean_name <- clean_rater_name(input$rater_name)
      rating_col <- paste0(input$code_column, "_", clean_name)
      df <- modified_data()
      df[df$row_number == current_row_number(), rating_col] <- 1
      modified_data(df)
      shinyjs::show("download_data")

      # Update metrics and contingency tables
      output$metrics_table <- renderTable({
        df <- metrics_df()
        if (!is.null(input$show_rows)) {
          df <- df[df$metric %in% input$show_rows, ]
        }
        df
      }, class = "grey-out-columns")

      output$contingency_table <- renderTable({
        contingency_tables()
      })

      # Sample next text
      req(input$code_column, input$rater_name, modified_data)
      clean_name <- clean_rater_name(input$rater_name)
      rating_col <- paste0(input$code_column, "_", clean_name)

      df <- modified_data()

      if(!rating_col %in% names(df)){
        df[[rating_col]] <- NA
        modified_data(df)
      }

      valid_rows <- df %>%
        filter(!is.na(.data[[input$code_column]]),  # Code column is not NA
               is.na(.data[[rating_col]]))          # Rating column is NA

      if (nrow(valid_rows) == 0) {
        showNotification("No more items to rate!", type = "message")
        return()
      }

      # Sample from valid rows
      sampled_row <- valid_rows %>%
        sample_n(1)


      # Update reactive values
      text_sample(sampled_row[[input$text_column]])
      current_row_number(sampled_row$row_number)
    })

    # Observe event for No button
    observeEvent(input$no_button, {
      req(text_sample(), input$code_column, current_row_number(), input$rater_name)
      clean_name <- clean_rater_name(input$rater_name)
      rating_col <- paste0(input$code_column, "_", clean_name)
      df <- modified_data()
      df[df$row_number == current_row_number(), rating_col] <- 0
      modified_data(df)
      shinyjs::show("download_data")

      # Update metrics and contingency tables
      output$metrics_table <- renderTable({
        df <- metrics_df()
        if (!is.null(input$show_rows)) {
          df <- df[df$metric %in% input$show_rows, ]
        }
        df
      })

      output$contingency_table <- renderTable({
        contingency_tables()
      })

      # Sample next text
      req(input$code_column, input$rater_name, modified_data)
      clean_name <- clean_rater_name(input$rater_name)
      rating_col <- paste0(input$code_column, "_", clean_name)

      df <- modified_data()

      if(!rating_col %in% names(df)){
        df[[rating_col]] <- NA
        modified_data(df)
      }

      valid_rows <- df %>%
        filter(!is.na(.data[[input$code_column]]),  # Code column is not NA
               is.na(.data[[rating_col]]))          # Rating column is NA

      if (nrow(valid_rows) == 0) {
        showNotification("No more items to rate!", type = "message")
        return()
      }

      # Sample from valid rows
      sampled_row <- valid_rows %>%
        sample_n(1)

      # Update reactive values
      text_sample(sampled_row[[input$text_column]])
      current_row_number(sampled_row$row_number)
    })

    # Reactive expression to calculate the total number of rated items for the selected code
    rated_items_count <- reactive({
      req(input$code_column, input$rater_name)
      clean_name <- clean_rater_name(input$rater_name)
      rating_col <- paste0(input$code_column, "_", clean_name)
      df <- modified_data()
      sum(!is.na(df[[rating_col]]))
    })

    # Render the total number of rated items
    # output$rated_items_count <- renderText({
    #   paste("n =", rated_items_count())
    # })

    output$rated_items_count <- renderText({
      req(modified_data(), input$code_column, input$rater_name)
      clean_name <- clean_rater_name(input$rater_name)
      rating_col <- paste0(input$code_column, "_", clean_name)
      df <- modified_data()
      n_rated <- sum(!is.na(df[[rating_col]]))

      if (!is.null(input$group_column) && input$group_column != "" && !is.null(input$subgroup_value) && input$subgroup_value != "") {
        subgroup_data <- df[df[[input$group_column]] == input$subgroup_value, ]
        other_data <- df[df[[input$group_column]] != input$subgroup_value, ]

        cm1 <- list(
          TP = sum(subgroup_data[[rating_col]] == 1 & subgroup_data[[input$code_column]] == 1, na.rm = TRUE),
          FP = sum(subgroup_data[[rating_col]] == 1 & subgroup_data[[input$code_column]] == 0, na.rm = TRUE),
          FN = sum(subgroup_data[[rating_col]] == 0 & subgroup_data[[input$code_column]] == 1, na.rm = TRUE),
          TN = sum(subgroup_data[[rating_col]] == 0 & subgroup_data[[input$code_column]] == 0, na.rm = TRUE)
        )

        cm2 <- list(
          TP = sum(other_data[[rating_col]] == 1 & other_data[[input$code_column]] == 1, na.rm = TRUE),
          FP = sum(other_data[[rating_col]] == 1 & other_data[[input$code_column]] == 0, na.rm = TRUE),
          FN = sum(other_data[[rating_col]] == 0 & other_data[[input$code_column]] == 1, na.rm = TRUE),
          TN = sum(other_data[[rating_col]] == 0 & other_data[[input$code_column]] == 0, na.rm = TRUE)
        )

        p_diff_value <- tryCatch({
          p_diff(cm1, cm2, metric = "kappa")
        }, error = function(e) {
          NA
        })
        n_diff_value <- tryCatch({
          n_diff(cm1, cm2, n_set = nrow(df), metric = "kappa")
        }, error = function(e) {
          NA
        })
        N = nrow(df)
        if (!is.na(p_diff_value) && !is.na(n_diff_value)) {
          paste("n =", n_rated, " | p_diff =", round(p_diff_value, 2), " | N_diff =", n_diff_value)
        } else if (!is.na(p_diff_value)) {
          paste("n =", n_rated, " | p_diff =", round(p_diff_value, 2))
        } else if (!is.na(n_diff_value)) {
          paste("n =", n_rated, " | N_diff =", n_diff_value)
        } else {
          paste("n =", n_rated)
        }
      } else {
        paste("n =", n_rated)
      }
    })
    # Reactive expression to calculate metrics for all, subgroup, and other
    metrics_df <- reactive({
      req(input$code_column,input$rater_name)
      clean_name <- clean_rater_name(input$rater_name)
      plausible_metrics(modified_data(), input$code_column, clean_name,input$group_column, input$subgroup_value)
    })

    # Render the metrics table with conditional row display
    output$metrics_table <- renderTable({
      df <- metrics_df()
      if (!is.null(input$show_rows)) {
        df <- df[df$metric %in% input$show_rows, ]
      }
      df
    })

    # Reactive expression to calculate contingency tables for all, subgroup, and other
    contingency_tables <- reactive({
      req(input$code_column,input$rater_name)
      clean_name <- clean_rater_name(input$rater_name)
      calculate_contingency_tables(modified_data(), input$code_column,clean_name, input$group_column, input$subgroup_value)
    })

    # Render the contingency table
    output$contingency_table <- renderTable({
      contingency_tables()
    })

    # Show the "Show Rows" checkbox group when metrics and contingency tables are available
    observe({
      req(metrics_df(), contingency_tables())
      shinyjs::show("show_rows")
    })

    # Download handler for exporting modified data
    output$download_data <- downloadHandler(
      filename = function() {
        paste("modified_data-", Sys.Date(), ".csv", sep = "")
      },
      content = function(file) {
        write.csv(modified_data(), file, row.names = FALSE)
      }
    )

    # Observe event for group column selection
    observeEvent(input$group_column, {
      updateSelectInput(session, "subgroup_value", choices = c("", unique(data()[[input$group_column]])))
    })

    # Observe event for subgroup value selection
    observeEvent(input$subgroup_value, {
      req(input$group_column)
      updateSelectInput(session, "subgroup_value", choices = c("", unique(data()[[input$group_column]])), selected = input$subgroup_value)
    })

    # Render the subgroup information message
    output$subgroup_info <- renderText({
      req(modified_data())
      N_all <- nrow(modified_data())
      if (!is.null(input$group_column) && input$group_column != "" && !is.null(input$subgroup_value) && input$subgroup_value != "") {
        subgroup_data <- modified_data()[modified_data()[[input$group_column]] == input$subgroup_value, ]
        N_subgroup <- nrow(subgroup_data)
        paste("N_subgroup: ", N_subgroup, " | N_all: ", N_all)
      } else {
        paste("N_all: ", N_all)
      }
    })
  })
}

# Function to calculate metrics
plausible_metrics <- function(df, code_column, rater_name,group_column, subgroup_value) {
  # Calculate tp, fp, fn, tn for all
  tp_all <- sum(df[[code_column]] == 1 & df[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
  fp_all <- sum(df[[code_column]] == 0 & df[[paste0(code_column, "_",rater_name)]] == 1, na.rm = TRUE)
  fn_all <- sum(df[[code_column]] == 1 & df[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)
  tn_all <- sum(df[[code_column]] == 0 & df[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

  baserate_all <- mean(df[[code_column]], na.rm = TRUE)
  df_all <- metrics_range(tp = tp_all, fp = fp_all, fn = fn_all, tn = tn_all, N = nrow(df), baserate = baserate_all, alpha = 0.05)
  df_all$group <- "All"

  if (!is.null(group_column) && group_column != "" && !is.null(subgroup_value) && subgroup_value != "") {
    subgroup_data <- df[df[[group_column]] == subgroup_value, ]
    other_data <- df[df[[group_column]] != subgroup_value, ]

    # Calculate tp, fp, fn, tn for subgroup
    tp_subgroup <- sum(subgroup_data[[code_column]] == 1 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fp_subgroup <- sum(subgroup_data[[code_column]] == 0 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fn_subgroup <- sum(subgroup_data[[code_column]] == 1 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)
    tn_subgroup <- sum(subgroup_data[[code_column]] == 0 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

    baserate_subgroup <- mean(subgroup_data[[code_column]], na.rm = TRUE)
    df_subgroup <- metrics_range(tp = tp_subgroup, fp = fp_subgroup, fn = fn_subgroup, tn = tn_subgroup, N = nrow(subgroup_data), baserate = baserate_subgroup, alpha = 0.05)
    df_subgroup$group <- subgroup_value

    # Calculate tp, fp, fn, tn for other
    tp_other <- sum(other_data[[code_column]] == 1 & other_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fp_other <- sum(other_data[[code_column]] == 0 & other_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fn_other <- sum(other_data[[code_column]] == 1 & other_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)
    tn_other <- sum(other_data[[code_column]] == 0 & other_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

    baserate_other <- mean(other_data[[code_column]], na.rm = TRUE)
    df_other <- metrics_range(tp = tp_other, fp = fp_other, fn = fn_other, tn = tn_other, N = nrow(other_data), baserate = baserate_other, alpha = 0.05)
    #df_other$group <- paste("Other than", subgroup_value)
    df_other$group <- paste("Other" )
    df <- rbind(df_all, df_subgroup, df_other)
  } else {
    df <- df_all
  }

  df=df[,c("group","metric","lower","mean","upper")]
  colnames(df)<-c("group","metric","lower","sample_value","upper")
  df
}

# Function to calculate contingency tables
calculate_contingency_tables <- function(df, code_column,rater_name, group_column, subgroup_value) {
  # Calculate tp, fp, fn, tn for all
  tp_all <- sum(df[[code_column]] == 1 & df[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
  fp_all <- sum(df[[code_column]] == 0 & df[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
  fn_all <- sum(df[[code_column]] == 1 & df[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)
  tn_all <- sum(df[[code_column]] == 0 & df[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

  contingency_table_all <- data.frame(
    group = c("All:Yes", "All:No"),
    "Actual Yes" = c(tp_all, fn_all),
    "Actual No" = c(fp_all, tn_all)
  )

  if (!is.null(group_column) && group_column != "" && !is.null(subgroup_value) && subgroup_value != "") {
    subgroup_data <- df[df[[group_column]] == subgroup_value, ]
    other_data <- df[df[[group_column]] != subgroup_value, ]

    # Calculate tp, fp, fn, tn for subgroup
    tp_subgroup <- sum(subgroup_data[[code_column]] == 1 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fp_subgroup <- sum(subgroup_data[[code_column]] == 0 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fn_subgroup <- sum(subgroup_data[[code_column]] == 1 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)
    tn_subgroup <- sum(subgroup_data[[code_column]] == 0 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

    contingency_table_subgroup <- data.frame(
      group = c(paste(subgroup_value, ":Yes"), paste(subgroup_value, ":No")),
      "Actual Yes" = c(tp_subgroup, fn_subgroup),
      "Actual No" = c(fp_subgroup, tn_subgroup)
    )

    # Calculate tp, fp, fn, tn for other
    tp_other <- sum(other_data[[code_column]] == 1 & other_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fp_other <- sum(other_data[[code_column]] == 0 & other_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fn_other <- sum(other_data[[code_column]] == 1 & other_data[[paste0(code_column, "_",rater_name)]] == 0, na.rm = TRUE)
    tn_other <- sum(other_data[[code_column]] == 0 & other_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

    contingency_table_other <- data.frame(
      group = c("Other:Yes", "Other:No"),
      "Actual Yes" = c(tp_other, fn_other),
      "Actual No" = c(fp_other, tn_other)
    )

    df <- rbind(contingency_table_all, contingency_table_subgroup, contingency_table_other)
  } else {
    df <- contingency_table_all
  }

  df
}
