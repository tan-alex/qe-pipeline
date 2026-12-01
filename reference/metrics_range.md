# Estimate the range of classification metrics

This function estimates the range (lower, mean, upper) of various
classification metrics, including precision, recall, accuracy, FDR, FOR,
and kappa.

## Usage

``` r
metrics_range(tp, fp, fn, tn, N, baserate, alpha = 0.05)
```

## Arguments

- tp:

  Integer. Number of true positives.

- fp:

  Integer. Number of false positives.

- fn:

  Integer. Number of false negatives.

- tn:

  Integer. Number of true negatives.

- N:

  Integer. Population size.

- baserate:

  Numeric. Proportion of positives in the population.

- alpha:

  Numeric. Significance level. Default is 0.05.

## Value

A data.frame with four columns: metric, lower, mean, and upper.

## Examples

``` r
metrics_range(tp = 50, fp = 10, fn = 5, tn = 100, N = 10000, baserate = 0.1, alpha = 0.05)
#>      metric     lower       mean     upper
#> 1 precision 0.7150000 0.83333333 0.9047000
#> 2    recall 0.4249629 0.66037736 0.8258330
#> 3  accuracy 0.8747500 0.94047619 0.9713900
#> 4       FDR 0.0953000 0.16666667 0.2850000
#> 5       FOR 0.0212000 0.04761905 0.1075000
#> 6     kappa 0.4661125 0.70379147 0.8475272
```
