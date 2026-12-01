#' Brainstorm Qualitative Codes for Epistemic Network Analysis (Codebook Output)
#'
#' This function reads text data from a CSV file and uses the GPT API to generate a codebook.
#' The codebook is a named list where each name is a qualitative code and its value is a definition
#' specific to the provided context and data. The resulting codebook is then converted into a data frame
#' with columns "code" and "definition" and saved as an Excel file for manual editing.
#'
#' @param file_path A character string specifying the path to the CSV file containing the text data.
#' @param text_column A character string indicating the column name in the CSV that contains the text data.
#' @param context A character string providing context or description to guide the codebook generation.
#' @param codebook_file An XLSX file with columns "code" and "definition" that serves as a starting codebook.
#'        (If you wish to use a previously saved codebook for further editing, supply its path here.)
#'        If not provided, GPT will generate the codebook from scratch.
#' @param output_file A character string specifying the output Excel file name for the generated codebook.
#'        Default is "CodebookExample.xlsx".
#'
#' @return A data frame containing the codebook with columns "code" and "definition".
#' @export
brainstorm_codes <- function(file_path,
                             text_column,
                             context,
                             codebook_file,
                             output_file) {
  data <- readr::read_csv(file_path)
  # Sample up to 5 lines randomly to keep the prompt short.
  sample_lines <- paste(sample(data[[text_column]], min(5, nrow(data)), replace = FALSE), collapse = "\n")

  # If a codebook file is provided, read it and create a named vector.
  if (!is.null(codebook_file)) {
    codebook_df <- readxl::read_excel(codebook_file)
    if (!all(c("code", "definition") %in% tolower(names(codebook_df)))) {
      stop("The codebook file must have columns 'code' and 'definition'.")
    }
    # Ensure column names are lowercase
    names(codebook_df) <- tolower(names(codebook_df))
    codes <- codebook_df$definition
    names(codes) <- codebook_df$code
  } else {
    # Otherwise, let GPT generate the codebook.
    codes <- character(0)
  }

  prompt <- paste(
    "You are a helpful assistant specialized in qualitative coding for Epistemic Network Analysis.",
    "Below is a random sample of text data from a dataset and the context in which this data was collected:",
    "\n--- Sample Text ---\n", sample_lines, "\n--- End Sample Text ---",
    "\nContext:", context,
    "\n\nBased on the sample text and the context provided, generate a codebook of no more than 10, ideally 5-8 potential qualitative binary codes for the dataset.",
    " The codebook must be in the form of an R named list where each name is a code and its value is a definition.",
    " The definitions must be specific to the data, context, and potential research questions; do not provide generic definitions.",
    " IMPORTANT: Output ONLY the R named list in the following strict format (with no extra commentary):",
    "\nlist(\"Code1\" = \"Definition for Code1\", \"Code2\" = \"Definition for Code2\", ...)",
    sep = "\n"
  )

  # If a codebook was provided, you may prepend it to the prompt as a starting point.
  if (length(codes) > 0) {
    existing_cb <- paste(sapply(seq_along(codes), function(i) {
      paste0(i, ". ", names(codes)[i], ": ", codes[i])
    }), collapse = "\n")
    prompt <- paste(prompt, "\n\nStarting codebook:\n", existing_cb, sep = "")
  }

  response <- call_gpt(prompt)
  message("GPT Prompt:\n", prompt)
  message("GPT Response:\n", response)

  # Extract the list(...) structure from GPT's output
  match <- stringr::str_extract(response, "list\\([\\s\\S]*\\)")
  if (is.na(match) || trimws(match) == "") {
    stop("Failed to extract codebook list from GPT response. Please check the prompt and output.")
  }
  match <- trimws(match)
  match <- gsub("^\\s*list\\(", "list(", match)
  match <- gsub("\\)\\s*$", ")", match)

  codebook <- tryCatch({
    eval(parse(text = match))
  }, error = function(e) {
    stop("Error evaluating codebook dictionary: ", e$message)
  })

  names(codebook) <- trimws(names(codebook))
  codebook <- codebook[nzchar(names(codebook))]

  if (!is.list(codebook) || is.null(names(codebook)) || any(names(codebook) == "")) {
    stop("Parsed codebook dictionary is invalid: missing or empty names.")
  }

  # Convert the named list to a data frame with columns "code" and "definition"
  codebook_df <- data.frame(
    code = names(codebook),
    definition = unlist(codebook),
    stringsAsFactors = FALSE
  )

  # Write the codebook to an Excel file
  writexl::write_xlsx(codebook_df, output_file)
  message("Codebook saved to '", output_file, "'.")

  return(codebook_df)
}
