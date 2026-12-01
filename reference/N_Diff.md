# Estimate p-value of a metric for from two group samples

Estimate p-value of a metric for from two group samples

Estimate the minimum n at which a metric may be significantly different

## Usage

``` r
n_diff(cm1, cm2, metric, n_set, n_bootstrap = 1000, alpha = 0.05)
```

## Arguments

- cm1:

  a list of non-negative values with names TP,FP,FN and TN, contingency
  matrix for group1

- cm2:

  a list of non-negative values with names TP,FP,FN and TN, contingency
  matrix for group2

- metric:

  a metric for p-value computation

- n_set:

  size of the data set

- n_bootstrap:

  number of bootstrap samples, default=1000

- alpha:

  significance level,default=0.05

## Value

the minimum n

## Details

For two group samples with contingency matrix cm1, cm2, estimate the
p-value using Welch t-test.

For two group samples with contingency matrix cm1, cm2, estimate the
minimum n at which the p-value using Welch t-test is small enough.

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai
