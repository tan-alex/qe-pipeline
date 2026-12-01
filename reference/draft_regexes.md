# Draft a Regex Dictionary Using GPT (XLSX Output)

Reads a CSV data file, a codebook from an XLSX file, and (optionally) a
CSV file containing few-shot examples. Sends these to GPT to brainstorm
and generate a dictionary of regular expressions for each code. The
resulting dictionary is saved as an XLSX file with two columns: "code"
and "regex", with each individual regex on its own row.

## Usage

``` r
draft_regexes(
  file_path,
  text_column,
  codebook_file,
  dictionary_file,
  few_shot_file = NULL,
  desired_regex_count = 3,
  context = "",
  temperature = 0.7
)
```

## Arguments

- file_path:

  Path to the CSV file containing your data.

- text_column:

  Name of the column in the data with the text to be analyzed.

- codebook_file:

  Path to an XLSX file with columns "code" and "definition" for the
  codebook.

- dictionary_file:

  Name of the XLSX file in which to save the regex dictionary (default
  "regexlistexample.xlsx").

- few_shot_file:

  Optional path to a CSV file with few-shot examples (columns 'text' and
  'codes').

- desired_regex_count:

  The minimum number of regexes GPT should generate for each code
  (default 3).

- context:

  Additional context to pass to GPT.

- temperature:

  The temperature to use for the GPT call (default 0.7).

## Value

A named list of regex patterns returned in memory, and an XLSX file on
disk.
