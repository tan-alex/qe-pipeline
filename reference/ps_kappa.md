# Perfect sample size for kappa test

Required perfect sample size for passing a kappa test

## Usage

``` r
ps_kappa(kappa0, baserate, N = 0, allowed_errors = 0, alpha = 0.05)
```

## Arguments

- kappa0:

  a kappa value to be tested, x should be in the range between 0 and 1

- baserate:

  classifier base rate

- N:

  population size, default=0 (indicating infinite size)

- allowed_errors:

  maximum number of items that are out of the proportion under
  consideration

- alpha:

  significance level, default=0.05, only value between 0.001 and 0.1 is
  accepted.

## Value

n: perfect sample size power: power of the test cost: cost of the test

## Details

Consider a set with N (or infinite) positive and negative elements.
Suppose the base rate of a classifier b is known. We want to test the
hypothesis Null hypothesis H0: kappa\<=kappa0, where kappa is the
Cohen's kappa of the classifier. This function finds a minimum random
sample size n for which if there are no more than "a=allowed_errors"
disagreement, the null hypothesis H0 can be rejected. In addition to the
perfect sample size n, the power and cost will be provided.

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai

## Examples

``` r
ps_kappa(0.65,baserate=0.1)
#> $n
#> [1] 60
#> 
#> $power
#> [1] 0.224236
#> 
#> $cost
#> [1] 267.5753
#> 
ps_kappa(0.65, baserate=0.12,N=10000,allowed_error=3,alpha=0.01)
#> $n
#> [1] 168
#> 
#> $power
#> [1] 0.2720796
#> 
#> $cost
#> [1] 617.4665
#> 
```
