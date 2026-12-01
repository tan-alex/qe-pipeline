#' Extracts and summarizes dataset descriptions for qualitative coding
#'
#' This function processes a given text file (PDF, DOCX, TXT, or HTML), extracts relevant content, and
#' summarizes it to provide context for qualitative coding.
#'
#' @param file_path The path to the input file (PDF, DOCX, TXT, or HTML).
#' @return A summarized version of the document content.
#' @export
contextify <- function(file_path) {
  # Detect file type
  file_ext <- tools::file_ext(file_path)

  # Extract text based on file type
  if (file_ext == "pdf") {
    text <- pdftools::pdf_text(file_path) %>% paste(collapse = "\n")
  } else if (file_ext == "txt") {
    text <- readLines(file_path, warn = FALSE) %>% paste(collapse = "\n")
  } else if (file_ext == "html") {
    text <- rvest::read_html(file_path) %>% rvest::html_text()
  } else if (file_ext == "docx") {
    doc <- officer::read_docx(file_path)
    text <- officer::docx_summary(doc)$text %>% paste(collapse = "\n")
  } else {
    stop("Unsupported file format. Please provide a PDF, TXT, DOCX, or HTML file.")
  }

  # Limit text length to avoid token overflow
  max_length <- 5000  # Adjust based on API limits
  if (nchar(text) > max_length) {
    text <- substr(text, 1, max_length)
  }

  # Construct the GPT prompt
  prompt <- paste(
    "The following is a dataset description or metadata document. Summarize its key aspects, focusing on the content of the dataset and its intended use.",
    "Do not include formatting details, citations, or unrelated metadata. The goal is to pass this context on to use while qualitatively coding the data. Ensure clarity and conciseness.",
    "Add a sentence at the end reflecting on possible research questions one could explore with the data. \n\n",
    text
  )

  # Call GPT API and assign the returned summary
  summary <- call_gpt(prompt)
  print(summary)

  # Save the summary to a text file
  writeLines(summary, "context_summary.txt")

  print("Summary saved to 'context_summary.txt'.")
  return(summary)
}
