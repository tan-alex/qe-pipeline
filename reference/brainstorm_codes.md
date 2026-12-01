# Brainstorm Qualitative Codes for Epistemic Network Analysis (Codebook Output)

This function reads text data from a CSV file and uses the GPT API to
generate a codebook. The codebook is a named list where each name is a
qualitative code and its value is a definition specific to the provided
context and data. The resulting codebook is then converted into a data
frame with columns "code" and "definition" and saved as an Excel file
for manual editing.

## Usage

``` r
brainstorm_codes(
  file_path,
  text_column,
  context,
  codebook_file = NULL,
  output_file = "codebook.xlsx"
)
```

## Arguments

- file_path:

  A character string specifying the path to the CSV file containing the
  text data.

- text_column:

  A character string indicating the column name in the CSV that contains
  the text data.

- context:

  A character string providing context or description to guide the
  codebook generation.

- codebook_file:

  An XLSX file with columns "code" and "definition" that serves as a
  starting codebook. (If you wish to use a previously saved codebook for
  further editing, supply its path here.) If not provided, GPT will
  generate the codebook from scratch.

- output_file:

  A character string specifying the output Excel file name for the
  generated codebook. Default is "codebook.xlsx".

## Value

A data frame containing the codebook with columns "code" and
"definition".
