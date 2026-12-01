#' Set the GPT API Key
#'
#' Stores the provided API key in the session environment for later use.
#'
#' @param key A string containing your API key.
#' @export
set_api_key <- function(key) {
  Sys.setenv("OPENAI_API_KEY" = key)
}

#' Call the GPT API
#'
#' Sends a prompt to an OpenAI-compatible chat completions API and returns the reply.
#' The model and endpoint default to the `qepipeline.model` and `qepipeline.base_url`
#' options, so any OpenAI-compatible provider can be used.
#'
#' @param prompt A string containing the user's prompt.
#' @param model The model name.
#' @param base_url The API base URL.
#' @param json If TRUE, ask the model to return a JSON object.
#' @param temperature Sampling temperature.
#' @return A string with the API response.
#' @export
call_gpt <- function(prompt,
                     model = getOption("qepipeline.model", "gpt-4o"),
                     base_url = getOption("qepipeline.base_url", "https://api.openai.com/v1"),
                     json = FALSE,
                     temperature = NULL) {
  key <- Sys.getenv("OPENAI_API_KEY")
  if (key == "") {
    stop("API key not found. Set it with set_api_key('YOUR_KEY').")
  }

  body <- list(
    model = model,
    messages = list(
      list(role = "system", content = "You are a helpful analyst specialized in qualitative coding and ENA."),
      list(role = "user", content = prompt)
    )
  )
  if (json) body$response_format <- list(type = "json_object")
  if (!is.null(temperature)) body$temperature <- temperature

  res <- httr::POST(
    paste0(base_url, "/chat/completions"),
    httr::add_headers(Authorization = paste("Bearer", key)),
    httr::content_type_json(),
    body = jsonlite::toJSON(body, auto_unbox = TRUE)
  )

  if (httr::status_code(res) != 200) {
    stop("API request failed with status ", httr::status_code(res), ": ",
         httr::content(res, as = "text", encoding = "UTF-8"))
  }

  out <- jsonlite::fromJSON(httr::content(res, as = "text", encoding = "UTF-8"), flatten = TRUE)
  out$choices$message.content
}

# Calls GPT in JSON mode and returns a named list of character vectors.
call_gpt_json <- function(prompt, ...) {
  res <- call_gpt(prompt, json = TRUE, ...)
  parse_named_list(res)
}

parse_named_list <- function(text) {
  out <- tryCatch(
    jsonlite::fromJSON(text, simplifyVector = TRUE),
    error = function(e) stop("Could not parse JSON from GPT: ", e$message)
  )
  if (!is.list(out) || is.null(names(out))) {
    stop("GPT did not return a JSON object.")
  }
  names(out) <- trimws(names(out))
  out <- out[nzchar(names(out))]
  out <- lapply(out, function(x) as.character(unlist(x)))
  out[lengths(out) > 0]
}
