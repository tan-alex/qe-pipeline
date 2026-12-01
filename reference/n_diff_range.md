# Sample Size Estimation for Group Metric Differences

Estimate the sample size needed to detect a difference in the metric
between two groups.

## Usage

``` r
n_diff_range(cm1, cm2, metric, N, d = 0.1, alpha = 0.05)
```

## Arguments

- cm1:

  a list of integers with names TP,FP,FN and TN, contingency matrix for
  group1

- cm2:

  a list of integers with names TP,FP,FN and TN, contingency matrix for
  group2

- metric:

  the name of a metric

- N:

  the population size

- d:

  overlap proportion, default=0.1

- alpha:

  significance level,default=0.05

## Value

the required sample size

## Details

For a sample with two contingency matrices cm1 and cm2 for two groups,
estimate the required sample size that a specific metric could be
different for the two groups

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai

## Examples

``` r
n_diff_range(cm1 = list(TP = 50, FP = 15, FN = 10, TN = 500),
             cm2 = list(TP = 20, FP = 20, FN = 20, TN = 200),
             metric = "kappa", N = 10000)
#> [1] 3633
```
