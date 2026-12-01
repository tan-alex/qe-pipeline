library(shiny)
library(shinyjs)
library(tidyverse)


shinyUI(fluidPage(
  useShinyjs(),
  titlePanel("Code Plausibility"),
  tags$style(HTML("
    .text-box {
      border: 1px solid #ccc;
      padding: 10px;
      margin: 10px 0;
      border-radius: 5px;
      background-color: #f9f9f9;
    }
    .rated-items-count {
      margin-left: 20px;
      font-size: 18px;  # Adjust the font size as needed
      vertical-align: middle;
    }
    .grey-out-columns th:last-child,
    .grey-out-columns td:last-child,
    .grey-out-columns th:nth-last-child(2),
    .grey-out-columns td:nth-last-child(2) {
      background-color: #f0f0f0; /* Lighter grey background */
      color: #a0a0a0; /* Lighter grey text */
    }
  ")),
  sidebarLayout(
    sidebarPanel(
      fileInput("file", "Upload CSV File"),
      uiOutput("text_column_ui"),
      uiOutput("code_column_ui"),
      uiOutput("rater_name_ui"),
      uiOutput("group_column_ui"),
      uiOutput("subgroup_value_ui"),
      textOutput("subgroup_info"),
      hidden(downloadButton("download_data", "Download"))
    ),
    mainPanel(
      uiOutput("text_sample_ui"),
      hidden(uiOutput("rating_ui")),
      div(class = "grey-out-columns", tableOutput("metrics_table")),
      hidden(checkboxGroupInput("show_rows", "Show Rows",
                                choices = c("precision", "recall", "accuracy", "FDR", "FOR", "kappa"),
                                selected = "kappa",
                                inline = TRUE)),
      tableOutput("contingency_table")
    )
  )
))
