calculator_ui <- function(id) {
  ns <- NS(id)
  sidebarLayout(
    sidebarPanel(
      sliderInput(ns("base_rate"), "Base Rate:", min = 0.001, max = 0.45, value = 0.1),
      sliderInput(ns("FDR"), "False Discovery Rate (FDR):", min = 0, max = 0.2, value = 0.05),
      sliderInput(ns("FOR"), "False Omission Rate (FOR):", min = 0, max = 0.2, value = 0.05)
    ),
    mainPanel(
      fluidRow(
        column(6, tableOutput(ns("results"))),
        column(6, tableOutput(ns("required_test_items")))
      )
    )
  )
}

calculator_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    n_pos <- reactive(ceiling(log(0.05) / log(1 - input$FDR)))
    n_neg <- reactive(ceiling(log(0.05) / log(1 - input$FOR)))

    results <- reactive({
      derive(list(b1 = input$base_rate, FDR = input$FDR, FOR = input$FOR))
    })

    output$results <- renderTable({
      r <- results()
      data.frame(
        Metric = c("Precision", "Recall", "Accuracy", "Kappa"),
        Value = c(r$precision, r$recall, r$accuracy, r$kappa)
      )
    })

    output$required_test_items <- renderTable({
      data.frame(
        Item = c("n_pos", "n_neg", "n_total"),
        Value = c(n_pos(), n_neg(), n_pos() + n_neg())
      )
    })
  })
}
