#' Evaluate Regex Hits for Each Code
#'
#' Given a data frame, a text column, and a regex dictionary (an R list where each key is a code
#' and its value is a vector of regex patterns), this function adds a new column for each code
#' indicating the specific regex patterns that matched each line of text.
#'
#' @param data A data frame containing the text data.
#' @param text_column A character string with the name of the column containing text.
#' @param regex_dict An R list of regex patterns (keys are codes, values are vectors of patterns).
#'
#' @return The original data frame with additional columns (one per code) containing the matching regexes.
#' @export
evaluate_regex_hits <- function(data, text_column, regex_dict) {
  # Input validation
  if (!text_column %in% names(data)) {
    stop("Text column '", text_column, "' not found in data")
  }

  # Pre-allocate list for results
  hit_columns <- vector("list", length(regex_dict))
  names(hit_columns) <- names(regex_dict)

  # Process each code
  for (code in names(regex_dict)) {
    regexes <- regex_dict[[code]]
    # Vectorized operation over all text lines
    hits <- vapply(data[[text_column]], function(line) {
      matching <- regexes[vapply(regexes, function(r) {
        stringr::str_detect(line, stringr::regex(r, ignore_case = TRUE))
      }, logical(1))]
      if (length(matching) == 0) "" else paste(matching, collapse = ", ")
    }, character(1))

    # Add to results
    data[[paste0(code, "_regex")]] <- hits
  }

  return(data)
}
