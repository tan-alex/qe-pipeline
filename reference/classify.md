# Code data with a trained classifier

Code data with a trained classifier

## Usage

``` r
classify(data, text_column, model_dir = "classifier", threshold = 0.5)
```

## Arguments

- data:

  A data frame.

- text_column:

  Name of the column with the text.

- model_dir:

  Folder with a model from \[train_classifier()\].

- threshold:

  Probability above which a code is applied.

## Value

The data with a 0/1 column for each code.
