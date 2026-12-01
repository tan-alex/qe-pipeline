# ---------------------------------------------------------------------
# HELPER FUNCTIONS
# ---------------------------------------------------------------------

get_regex_patterns <- function(codes, data, few_shot_examples, desired_regex_count = 10, context = "", temperature = 0.7) {
  # Convert codes to formatted list for GPT prompt.
  if (!is.null(names(codes)) && any(nzchar(names(codes)))) {
    codes_prompt <- paste(sapply(seq_along(codes), function(i) {
      paste0(i, ". ", names(codes)[i], ": ", codes[i])
    }), collapse = "\n")
  } else {
    codes_prompt <- paste(paste0(seq_along(codes), ". ", codes), collapse = "\n")
  }

  # Optionally sample lines from data
  sample_lines <- paste(sample(data, min(length(data), 50)), collapse = "\n - ")

  # Format few-shot examples
  few_shot_text <- paste0(
    "Here are some example text snippets and the corresponding qualitative codes they match:\n\n",
    paste(paste0(
      "Text: \"", few_shot_examples$text, "\"\n",
      "Coded as: ", few_shot_examples$codes, "\n"
    ), collapse = "\n")
  )

  # Construct the GPT prompt
  prompt <- paste(
    "We have the following data. Here is a small sample of text lines:",
    "\n--- Sample Text ---\n", sample_lines, "\n--- End Sample Text ---",
    "\nContext:", context,
    "\n\nWe also have the following list of qualitative codes with their definitions:",
    "\n", codes_prompt,
    "\n\nFor each code above, generate at least", desired_regex_count,
    "distinct regular expressions that reliably capture the presence of the code in text.",
    "Adhere to the following guidelines:",
    "\n1: The regexes should be based on actual language present in the data, as indicated by the context and definitions provided.",
    "\n2: Ensure that different codes do not share the same regexes.",
    "\n3: Do not output null values or keys with empty regex lists.",
    "\n4 (IMPORTANT): Regexes should not overfit; prefer general singular keywords over hyperspecific phrases.",
    "\n5 (IMPORTANT): Output ONLY an R named list in the following strict format with no extra commentary:",
    "\nlist(\"Code1\" = \"Regex1\", \"Code2\" = \"Regex2\", ...)",
    "\n\nHere are some few-shot examples of correctly coded text snippets:\n\n",
    few_shot_text,
    "\n\nNow generate the regex patterns using a temperature of", temperature, ".",
    sep = "\n"
  )

  response <- call_gpt(prompt)
  message("GPT Prompt:\n", prompt)
  message("GPT Response:\n", response)

  # Use the helper function to extract the first balanced list
  match <- extract_balanced_list(response)
  if (is.na(match) || trimws(match) == "") {
    stop("Failed to extract a balanced regex list from GPT response. Please check the prompt and output.")
  }

  match <- trimws(match)
  match <- gsub("^\\s*list\\(", "list(", match)
  match <- gsub("\\)\\s*$", ")", match)

  result <- tryCatch({
    eval(parse(text = match))
  }, error = function(e) {
    stop("Error evaluating regex dictionary: ", e$message)
  })

  names(result) <- trimws(names(result))
  result <- result[nzchar(names(result))]

  if (!is.list(result) || is.null(names(result)) || any(names(result) == "")) {
    stop("Parsed regex dictionary is invalid: missing or empty names.")
  }

  return(result)
}

extract_balanced_list <- function(text) {
  start <- regexpr("list\\(", text)
  if (start == -1) return(NA)
  count <- 0
  pos <- start
  n <- nchar(text)
  for (i in seq(start, n)) {
    char <- substr(text, i, i)
    if (char == "(") {
      count <- count + 1
    } else if (char == ")") {
      count <- count - 1
      if (count == 0) {
        return(substr(text, start, i))
      }
    }
  }
  return(NA)
}

load_predefined_examples <- function() {
  few_shot_path <- system.file("extdata/infrastructure", "few_shot_examples.csv", package = "QEPipeline")
  if (few_shot_path == "") {
    warning("Few-shot examples file not found. Using default examples.")
    # Return a minimal default data frame
    return(data.frame(
      text = "I learned a lot from this exercise",
      codes = "Learning",
      stringsAsFactors = FALSE
    ))
  }
  readr::read_csv(few_shot_path)
}

apply_codes <- function(data, text_column, regex_dict, output_file = NULL) {
  for (code in names(regex_dict)) {
    pattern <- paste(regex_dict[[code]], collapse = "|")
    data[[code]] <- as.integer(
      stringr::str_detect(
        data[[text_column]], # TODO
        stringr::regex(pattern, ignore_case = TRUE)
      )
    )
  }

  # Write to CSV only if an output file is provided
  if (!is.null(output_file)) {
    readr::write_csv(data, output_file)
    message("Coding applied and saved to '", output_file, "'.")
  }

  # Print base rates
  code_base_rates <- sapply(data[names(regex_dict)], mean, na.rm = TRUE)
  base_rate_df <- data.frame(Code = names(code_base_rates), Base_Rate = code_base_rates)
  message("Base rates:")
  print(base_rate_df)

  return(data)
}



# ---------------------------------------------------------------------
# PRIMARY EXPORTED FUNCTIONS
# ---------------------------------------------------------------------

#' Draft a Regex Dictionary Using GPT (XLSX Output)
#'
#' Reads a CSV data file, a codebook from an XLSX file, and (optionally) a CSV file containing few-shot examples.
#' Sends these to GPT to brainstorm and generate a dictionary of regular expressions for each code.
#' The resulting dictionary is saved as an XLSX file with two columns: "code" and "regex",
#' with each individual regex on its own row.
#'
#' @param file_path Path to the CSV file containing your data.
#' @param text_column Name of the column in the data with the text to be analyzed.
#' @param codebook_file Path to an XLSX file with columns "code" and "definition" for the codebook.
#' @param dictionary_file Name of the XLSX file in which to save the regex dictionary (default "regexlistexample.xlsx").
#' @param few_shot_file Optional path to a CSV file with few-shot examples (columns 'text' and 'codes').
#' @param desired_regex_count The minimum number of regexes GPT should generate for each code (default 3).
#' @param context Additional context to pass to GPT.
#' @param temperature The temperature to use for the GPT call (default 0.7).
#'
#' @return A named list of regex patterns returned in memory, and an XLSX file on disk.
#' @export
draft_regexes <- function(file_path, text_column,
                          codebook_file,
                          dictionary_file,
                          few_shot_file = NULL,
                          desired_regex_count = 3,
                          context = "",
                          temperature = 0.7) {

  df <- readr::read_csv(file_path)
  text_vec <- df[[text_column]]

  # Read the codebook from XLSX (requires readxl)
  codebook_df <- readxl::read_excel(codebook_file)
  if (!all(c("code", "definition") %in% tolower(names(codebook_df)))) {
    stop("The codebook file must have columns 'code' and 'definition'.")
  }
  # Ensure the column names are lowercase
  names(codebook_df) <- tolower(names(codebook_df))

  # Create a named vector: names = code, values = definition
  codes <- codebook_df$definition
  names(codes) <- codebook_df$code

  # Load few-shot examples (fallback if not provided)
  if (!is.null(few_shot_file) && file.exists(few_shot_file)) {
    few_shot_examples <- readr::read_csv(few_shot_file)
  } else {
    few_shot_examples <- load_predefined_examples()
  }

  regex_dict <- get_regex_patterns(codes, text_vec, few_shot_examples,
                                   desired_regex_count = desired_regex_count,
                                   context = context,
                                   temperature = temperature)

  # Convert the regex dictionary (an R list) to a data frame with columns "code" and "regex"
  regex_df <- do.call(rbind, lapply(names(regex_dict), function(code) {
    # If there are multiple regexes per code, create one row per regex
    data.frame(code = code, regex = regex_dict[[code]], stringsAsFactors = FALSE)
  }))

  # Write the regex dictionary to an XLSX file (requires writexl)
  writexl::write_xlsx(regex_df, dictionary_file)
  message("Regex dictionary saved to '", dictionary_file, "' as XLSX.")

  return(regex_dict)
}
#' Apply a Regex Dictionary to Data
#'
#' Reads your data from a CSV file, loads an XLSX file containing the regex dictionary,
#' and applies the regex patterns for binary coding. The XLSX file should have columns "code" and "regex".
#' If a code appears multiple times, all its regexes will be combined.
#' The final coded output is saved as an XLSX file.
#'
#' @param file_path Path to the CSV file containing your data.
#' @param text_column Name of the column containing text to be analyzed.
#' @param dictionary_file Path to the XLSX file with the regex dictionary.
#' @param output_file Name of the XLSX file where binary-coded results will be saved.
#' @export
apply_regexes <- function(file_path, text_column,
                          dictionary_file,
                          output_file = "coded_data.xlsx") {

  df <- readr::read_csv(file_path)

  # Read the regex dictionary from the XLSX file
  regex_df <- readxl::read_excel(dictionary_file)
  names(regex_df) <- tolower(names(regex_df))
  if (!all(c("code", "regex") %in% names(regex_df))) {
    stop("The regex dictionary file must have columns 'code' and 'regex'.")
  }

  # Group regexes by code if there are multiple rows per code
  regex_list <- split(regex_df$regex, regex_df$code)

  # Apply the regex patterns to the data; pass NULL to avoid writing CSV internally.
  coded_data <- apply_codes(df, text_column, regex_list, output_file = NULL)

  # Write the final coded output as XLSX using openxlsx
  openxlsx::write.xlsx(coded_data, output_file)
  message("Coded data saved to '", output_file, "'.")

  return(coded_data)
}
