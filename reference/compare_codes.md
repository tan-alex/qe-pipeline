# Compare two sets of codes

Reports agreement between two coders (a person and a classifier, or a
person and a regex list) for each code.

## Usage

``` r
compare_codes(human, predicted, codes)
```

## Arguments

- human:

  A data frame with the reference codes.

- predicted:

  A data frame with the same rows and the codes to check.

- codes:

  Code columns to compare.

## Value

A data frame with kappa, precision and recall for each code.
