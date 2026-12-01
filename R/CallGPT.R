#' Set the GPT API Key
#'
#' Stores the provided API key in the session environment for later use.
#'
#' @param key A string containing your GPT API key.
#' @export
set_api_key <- function(key) {
  Sys.setenv("OPENAI_API_KEY" = key)
}

#' Call the GPT API
#'
#' Sends a prompt to the GPT-4 API using the stored API key and returns the assistant's reply.
#'
#' @param prompt A string containing the user's prompt.
#' @return A string with the API response.
#' @export
call_gpt <- function(prompt) {
  key <- Sys.getenv("OPENAI_API_KEY")

  if (key == "") {
    stop("API key not found. Please set the API key using set_api_key('YOUR_KEY').")
  }

  print("starting API call...")
  url <- "https://api.openai.com/v1/chat/completions"
  response <- httr::POST(
    url,
    httr::add_headers(Authorization = paste("Bearer", key)),
    httr::content_type_json(),
    body = jsonlite::toJSON(list(
      model = "gpt-4",
      messages = list(
        list(role = "system", content = "You are a helpful analyst specialized in qualitative coding and ENA."),
        list(role = "user", content = prompt)
      )
    ), auto_unbox = TRUE)
  )

  status_code <- httr::status_code(response)
  if (status_code != 200) {
    stop("API request failed with status: ", status_code)
  } else {
    print("API request successful")
  }

  content <- httr::content(response, as = "text", encoding = "UTF-8")
  json_data <- jsonlite::fromJSON(content, flatten = TRUE)
  return(json_data$choices$message.content)
}
