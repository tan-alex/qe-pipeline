# Perfect sample for kappa estimate

Estimate minimum kappa for given perfect sample

## Usage

``` r
ps_est_kappa(n, baserate, N = 0, allowed_errors = 0, alpha = 0.05)
```

## Arguments

- n:

  an integer, perfect sample size

- baserate:

  classifer base rate

- N:

  population size, default=0 (indicating infinite size)

- allowed_errors:

  maximum number of items that are out of the proportion under
  consideration

- alpha:

  significance level, default=0.05, only value between 0.001 and 0.1 is
  accepted.

## Value

a lower bound of kappa

## Details

Consider a set with N (or infinite) positive and negative elements.
Suppose the base rate of a classifier b is known, and we got a random
perfect sample of size n, with not more than a = allowed_errors, this
function finds a minimum kappa.

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai

## Examples

``` r
ps_est_kappa(100,baserate=0.1)
#> [1] 0.8112928
ps_est_kappa(100, baserate=0.12,N=10000,allowed_error=3,alpha=0.01)
#> [1] 0.2989026
```
