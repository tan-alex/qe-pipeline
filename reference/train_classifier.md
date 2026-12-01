# Train a BERT classifier on labeled lines

Fine-tunes a transformer model (BERT, DeBERTa, etc.) to predict all
codes at once, holding out part of the labels to report how well it
agrees with them. Needs Python with the \`torch\` and \`transformers\`
packages, reached through \`reticulate\`.

## Usage

``` r
train_classifier(
  labels,
  text_column,
  codes = NULL,
  model = "distilbert-base-uncased",
  output_dir = "classifier",
  holdout = 0.2,
  epochs = 3,
  seed = 1
)
```

## Arguments

- labels:

  A data frame of labeled lines, or a path to an XLSX or CSV file, such
  as the corrected output of \[label_sample()\].

- text_column:

  Name of the column with the text.

- codes:

  Code columns to learn. Defaults to every 0/1 column except \`row\`.

- model:

  A Hugging Face model name.

- output_dir:

  Folder to save the trained model in.

- holdout:

  Share of lines held out for the agreement check.

- epochs:

  Number of training passes.

- seed:

  Seed for the split and the training.

## Value

Invisibly, a list with \`model_dir\` and \`agreement\` (see
\[compare_codes()\]).
