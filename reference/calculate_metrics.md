# Calculate Classification Metrics

This function calculates various classification metrics based on the
contingency table values.

## Usage

``` r
calculate_metrics(n1, n2, n3, n4, metrics)
```

## Arguments

- n1:

  Numeric. True Positives (TP).

- n2:

  Numeric. False Positives (FP).

- n3:

  Numeric. False Negatives (FN).

- n4:

  Numeric. True Negatives (TN).

- metrics:

  Character vector. Metrics to calculate. Possible values are "b1",
  "b2", "precision", "recall", "accuracy", "FDR", "FOR", and "kappa".

## Value

A list with the calculated metrics.

## Examples

``` r
calculate_metrics(50, 10, 5, 100, c("precision", "recall", "accuracy"))
#> $precision
#> [1] 0.8333333
#> 
#> $recall
#> [1] 0.9090909
#> 
#> $accuracy
#> [1] 0.9090909
#> 
calculate_metrics(30, 20, 10, 40, c("FDR", "FOR", "kappa"))
#> $FDR
#> [1] 0.4
#> 
#> $FOR
#> [1] 0.2
#> 
#> $kappa
#> [1] 0.4
#> 
```
