#' Detect document structure using GPT.
#'
#' This function sends a sample of the document text to GPT and asks it to describe the structure,
#' including how speaker names are indicated and how dialogue text follows. It returns a list of
#' suggested parsing rules (e.g., a delimiter and a regex pattern).
#'
#' @param sample_text A character string containing a sample of the document text.
#'
#' @return A list containing suggested parsing rules. For example:
#'         list(delimiter = " : ", pattern = "^(\\S+)\\s*:\\s*(.*)$")
#' @export
detect_document_structure <- function(sample_text) {
  prompt <- paste(
    "Analyze the following document sample and provide a JSON object describing its structure.",
    "Identify how speaker names are separated from dialogue. Include keys 'delimiter' and 'pattern',",
    "where 'delimiter' is the character sequence separating the speaker and text, and 'pattern' is a",
    "regular expression to capture the speaker and dialogue. For example:",
    "{\"delimiter\": \" - \", \"pattern\": \"^(\\\\S+)\\\\s*-\\\\s*(.*)$\"}",
    "\n\nDocument sample:\n", sample_text
  )

  response <- call_gpt(prompt, json = TRUE)

  # Parse GPT's JSON response
  rules <- jsonlite::fromJSON(response)
  return(rules)
}

#' Extract and structure text from a PDF file with dynamic structure detection.
#'
#' Reads a PDF file, uses GPT to detect its structure, and extracts text accordingly.
#' Identifies speakers and their associated dialogue while capturing metadata.
#'
#' @param pdf_path The file path to the PDF document.
#'
#' @return A tibble containing extracted text with columns: Group, Location, Language, Speaker, and Text.
#' @export
extract_text_from_pdf_dynamic <- function(pdf_path) {
  # Read and process lines from the PDF
  lines <- pdftools::pdf_text(pdf_path) %>%
    stringr::str_split("\n") %>%
    unlist() %>%
    stringr::str_trim()

  if (length(lines) < 3) {
    return(NULL)
  }

  # Parse the introductory line for metadata (e.g., Group, Location, Language)
  intro <- parse_intro_line(lines[1])

  # Use a sample of text (e.g., lines 2 to 21) to detect structure
  sample_text <- paste(lines[2:21], collapse = "\n")
  rules <- detect_document_structure(sample_text)

  # Use detected rules; fallback defaults if necessary
  delimiter <- ifelse(!is.null(rules$delimiter), rules$delimiter, " - ")
  pattern <- ifelse(!is.null(rules$pattern), rules$pattern, paste0("^(.+?)\\s*", delimiter, "\\s*(.*)$"))

  pdf_data <- tibble(Group = character(), Location = character(), Language = character(),
                     Speaker = character(), Text = character())

  # Loop through document lines starting from line 4
  for (line in lines[4:length(lines)]) {
    if (stringr::str_detect(line, pattern)) {
      parts <- stringr::str_match(line, pattern)
      speaker_candidate <- stringr::str_trim(parts[2])
      text <- stringr::str_trim(parts[3])

      # A simple heuristic: if speaker_candidate contains one word, treat it as the speaker
      if (stringr::str_count(speaker_candidate, "\\S+") == 1) {
        speaker <- speaker_candidate
        pdf_data <- pdf_data %>% tibble::add_row(Group = intro$Group,
                                                 Location = intro$Location,
                                                 Language = intro$Language,
                                                 Speaker = speaker,
                                                 Text = text)
      } else {
        # If the line doesn't match a new speaker, append to the previous text
        if (nrow(pdf_data) > 0) {
          pdf_data$Text[nrow(pdf_data)] <- paste(pdf_data$Text[nrow(pdf_data)], line)
        }
      }
    } else if (nrow(pdf_data) > 0) {
      pdf_data$Text[nrow(pdf_data)] <- paste(pdf_data$Text[nrow(pdf_data)], line)
    }
  }

  return(pdf_data)
}

#' Process multiple PDF files with dynamic structure detection.
#'
#' Iterates through all PDF files in a specified directory, extracting structured text using the dynamic parser,
#' and saves the results as a CSV file.
#'
#' @param folder_path The directory containing PDF files to process.
#' @param output_file The file path for the output CSV file.
#'
#' @return Saves extracted data to a CSV file and prints a success message.
#' @export
process_pdfs_dynamic <- function(folder_path, output_file) {
  pdf_files <- list.files(folder_path, pattern = "\\.pdf$", full.names = TRUE)
  parsed_data <- list()

  for (pdf_file in pdf_files) {
    pdf_data <- extract_text_from_pdf_dynamic(pdf_file)
    if (!is.null(pdf_data)) {
      parsed_data <- append(parsed_data, list(pdf_data))
    }
  }

  all_data <- dplyr::bind_rows(parsed_data)
  readr::write_csv(all_data, output_file)
  print(paste("Data successfully parsed and saved to", output_file))
}

# Splits a header like "GROUP A. HOUSTON, 11:00 AM, ENGLISH" into group, location and language.
parse_intro_line <- function(line) {
  parts <- trimws(strsplit(line, ",")[[1]])
  head <- trimws(strsplit(parts[1], "\\.")[[1]])
  list(
    Group = head[1],
    Location = if (length(head) > 1) head[2] else NA_character_,
    Language = parts[length(parts)]
  )
}
