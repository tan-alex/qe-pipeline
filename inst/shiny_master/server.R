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
