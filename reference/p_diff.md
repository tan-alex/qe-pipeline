# Estimate p-value of a metric for from two group samples

Estimate p-value of a metric for from two group samples

## Usage

``` r
p_diff(
  cm1,
  cm2,
  n_sample = 0,
  metric,
  n_set = 0,
  n_bootstrap = 1000,
  alpha = 0.05
)
```

## Arguments

- cm1:

  a list of non-negative values with names TP,FP,FN and TN, contingency
  matrix for group1

- cm2:

  a list of non-negative values with names TP,FP,FN and TN, contingency
  matrix for group2

- n_sample:

  the sample size. Default=0, indicating sum of the size of cm1 and cm2.

- metric:

  a metric for p-value computation

- n_set:

  size of the data set,default = 0 (indicating infinite set size)

- n_bootstrap:

  number of bootstrap samples, default=1000

- alpha:

  significance level,default=0.05

## Value

the p-values of the metric,

## Details

For two group samples with contingency matrix cm1, cm2, estimate the
p-value using Welch t-test.

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai
