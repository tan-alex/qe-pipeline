# Pre-label a sample of lines with GPT

First step in training a classifier. Samples lines from the data, asks
GPT which codes apply to each one, and saves the result so a person can
correct the labels before passing them to \[train_classifier()\].

## Usage

``` r
label_sample(
  data,
  text_column,
  codebook_file,
  n = 300,
  output_file = "labels.xlsx",
  batch_size = 20,
  seed = NULL
)
```

## Arguments

- data:

  A data frame.

- text_column:

  Name of the column with the text.

- codebook_file:

  Path to an XLSX file with columns "code" and "definition".

- n:

  Number of lines to sample.

- output_file:

  Where to save the labels (XLSX).

- batch_size:

  Number of lines sent to GPT in each request.

- seed:

  Optional seed for the sample.

## Value

A data frame with \`row\`, the text, and a 0/1 column for each code.
