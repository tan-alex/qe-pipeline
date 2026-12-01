# Estimate confidence interval and standard error of classification metrics from one sample.

Estimate the confidence interval and standard error of classification
metrics from one sample.

## Usage

``` r
bootstrap_metrics(
  cm,
  n_sample,
  metrics = c("b1", "b2", "precision", "recall", "accuracy", "FDR", "FOR", "kappa"),
  n_set = 0,
  n_bootstrap = 1000,
  conf_level = 0.95
)
```

## Arguments

- cm:

  a list of non-negative values with names TP,FP,FN and TN, contingency
  matrix for group1

- n_sample:

  the sample size

- metrics:

  a list of metrics whose CI and SE are estimated.
  Default=c("b1","b2","precision","recall","accuracy","FDR","FOR","kappa")

- n_set:

  size of the data set,default = 0 (indicating infinite set size)

- n_bootstrap:

  number of bootstrap samples, default=1000

- conf_level:

  significance level,default=0.95

## Value

the values of the metrics, confidence intervals and standard errors

## Details

For a sample with a contingency matrix cm, the confidence interval and
standard error are estimated using bootstraping method.

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai

## Examples

``` r
bootstrap_metrics(list(TP = 50, FP = 10, FN = 5, TN = 435), n_sample = 500, n_bootstrap = 200)
#> $original_metrics
#> $original_metrics$b1
#> [1] 0.12
#> 
#> $original_metrics$b2
#> [1] 0.11
#> 
#> $original_metrics$precision
#> [1] 0.8333333
#> 
#> $original_metrics$recall
#> [1] 0.9090909
#> 
#> $original_metrics$accuracy
#> [1] 0.97
#> 
#> $original_metrics$FDR
#> [1] 0.1666667
#> 
#> $original_metrics$FOR
#> [1] 0.01136364
#> 
#> $original_metrics$kappa
#> [1] 0.8526523
#> 
#> 
#> $se_metrics
#>          b1          b2   precision      recall    accuracy         FDR 
#> 0.014025644 0.014199597 0.047496252 0.037081018 0.007309215 0.047496252 
#>         FOR       kappa 
#> 0.005014225 0.035830214 
#> 
#> $ci_metrics
#>            b1     b2 precision    recall accuracy        FDR         FOR
#> 2.5%  0.09395 0.0840 0.7354353 0.8405474    0.956 0.08048088 0.002293447
#> 97.5% 0.14800 0.1381 0.9195191 0.9811727    0.982 0.26456471 0.020738524
#>           kappa
#> 2.5%  0.7806362
#> 97.5% 0.9154464
#> 
```
