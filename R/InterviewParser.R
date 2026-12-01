#' Parse title from header.
#'
#' Extracts the title from the first line of the document text.
#'
#' @param line A character string containing the first line of the document.
#'
#' @return A list containing the extracted Title.
parse_title <- function(line) {
  return(list(Title = line))
}

#' Extract and structure text from a file.
#'
#' Reads a file (PDF, DOCX, or TXT), extracts text, and structures it into a data frame.
#' Identifies speakers and their associated dialogue while capturing the document title.
#'
#' @param file_path The file path to the document.
#' @param delimiter A character string used to separate the speaker name and text.
#'                  Default is " – " (space, en-dash, space).
#' @param header_size An integer specifying the number of header lines to skip before parsing dialogue.
#'                    The title is extracted from the first line.
#'
#' @return A tibble containing extracted text with columns: Title, Speaker, and Text.
extract_text_from_file <- function(file_path, delimiter, header_size) {
  ext <- tolower(tools::file_ext(file_path))
  lines <- NULL

  if (ext == "pdf") {
    lines <- pdftools::pdf_text(file_path) %>%
      stringr::str_split("\n") %>%
      unlist() %>%
      stringr::str_trim()
  } else if (ext == "docx") {
    doc <- officer::read_docx(file_path)
    doc_summary <- officer::docx_summary(doc)
    lines <- doc_summary$text
    lines <- stringr::str_trim(lines)
  } else if (ext == "txt") {
    lines <- readLines(file_path, warn = FALSE) %>%
      stringr::str_trim()
  } else {
    stop("Unsupported file format: ", ext)
  }

  if (length(lines) < header_size + 1) {
    return(NULL)
  }

  if (header_size > 0) {
    header <- parse_title(lines[1])
    title <- header$Title
  } else {
    title <- tools::file_path_sans_ext(basename(file_path))
  }

  text_data <- tibble(Title = character(), Speaker = character(), Text = character())

  for (line in lines[(header_size + 1):length(lines)]) {
    if (stringr::str_detect(line, delimiter)) {
      parts <- stringr::str_split(line, delimiter, n = 2, simplify = TRUE)
      speaker_candidate <- stringr::str_trim(parts[1])
      text <- stringr::str_trim(parts[2])

      if (stringr::str_count(speaker_candidate, "\\S+") == 1) {
        speaker <- speaker_candidate
        text_data <- text_data %>% tibble::add_row(Title = title, Speaker = speaker, Text = text)
      } else {
        if (nrow(text_data) > 0) {
          text_data$Text[nrow(text_data)] <- paste(text_data$Text[nrow(text_data)], line)
        }
      }
    } else if (nrow(text_data) > 0) {
      text_data$Text[nrow(text_data)] <- paste(text_data$Text[nrow(text_data)], line)
    }
  }

  return(text_data)
}

#' Process multiple files and compile extracted text.
#'
#' Iterates through all PDF, DOCX, and TXT files in a specified directory, extracting structured text
#' using the specified delimiter and header size, and saving the results as a CSV file.
#'
#' @param folder_path The directory containing files to process.
#' @param output_file The file path for the output CSV file.
#' @param delimiter A character string used to separate the speaker name and text.
#'                  Default is " – " (space, en-dash, space).
#' @param header_size An integer specifying the number of header lines to skip before parsing dialogue.
#'
#' @return Saves extracted data to a CSV file and prints a success message.
#' @export
process_files <- function(folder_path, output_file, delimiter, header_size) {
  files <- list.files(folder_path, pattern = "\\.(pdf|docx|txt)$", ignore.case = TRUE, full.names = TRUE)
  parsed_data <- list()

  for (file in files) {
    file_data <- extract_text_from_file(file, delimiter = delimiter, header_size = header_size)
    if (!is.null(file_data)) {
      parsed_data <- append(parsed_data, list(file_data))
    }
  }

  all_data <- dplyr::bind_rows(parsed_data)
  readr::write_csv(all_data, output_file)
  print(paste("Data successfully parsed and saved to", output_file))
}
