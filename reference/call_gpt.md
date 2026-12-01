# Call the GPT API

Sends a prompt to an OpenAI-compatible chat completions API and returns
the reply. The model and endpoint default to the \`qepipeline.model\`
and \`qepipeline.base_url\` options, so any OpenAI-compatible provider
can be used.

## Usage

``` r
call_gpt(
  prompt,
  model = getOption("qepipeline.model", "gpt-4o"),
  base_url = getOption("qepipeline.base_url", "https://api.openai.com/v1"),
  json = FALSE,
  temperature = NULL
)
```

## Arguments

- prompt:

  A string containing the user's prompt.

- model:

  The model name.

- base_url:

  The API base URL.

- json:

  If TRUE, ask the model to return a JSON object.

- temperature:

  Sampling temperature.

## Value

A string with the API response.
