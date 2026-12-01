# Estimate the Range of a Statistic from a Sample Contingency Matrix

Estimate the range of a classification metric from a sample contingency
matrix.

## Usage

``` r
range_est(cm, metric, N, alpha = 0.05)
```

## Arguments

- cm:

  a list of integers with names TP,FP,FN and TN

- metric:

  the name of a metric

- N:

  the population size

- alpha:

  significance level,default=0.05

## Value

min, max and the sample value x of the range of the metric

## Details

The sample contingency matrix is given as raw counts, TP, FP, FN and TN.
The sample size n = TP+FP+FN+TN. The range of a specific classification
metric, including baserate of the classifier b1, actual base rate b2,
precision, recall, accuracy, FDR, FOR and kappa. To estimate the range
of a specific metric, we first estimate the range of b1 and b2, then for
each given pair of b1 and b2, we estimate the range of tp (true
positives). The range of the specific metric is estimated as the minimum
and the maximum of the metric in the estimated ranges of b1, b2 and tp.

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai

## Examples

``` r
range_est(cm=list(TP=20,FP=5,FN=2,TN=85),metric="kappa",N=10000,alpha=0.05)
#> $max
#> [1] 1
#> 
#> $min
#> [1] 0.1263651
#> 
#> $x
#> [1] 0.8117195
#> 
```
