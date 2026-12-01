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
