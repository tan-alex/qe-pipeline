# Perfect sample proportion estimate

Given a perfect sample size, estimate the minimum proportion

## Usage

``` r
ps_est_proportion(n, N = 0, allowed_errors = 0, alpha = 0.05)
```

## Arguments

- n:

  an integer, perfect sample size

- N:

  population size, default=0 (indicating infinite size)

- allowed_errors:

  maximum number of items that are out of the proportion under
  consideration

- alpha:

  significance level, default=0.05, only value between 0.001 and 0.1 is
  accepted.

## Value

a lower bound of the proportion

## Details

Consider a set with N (or infinite) positive and negative elements.
Suppose a perfect random sample with size n is given, namely, a random
sample of size n that are all positives with less than "a=allowed_error"
negatives, what would be the proportion of positives in the set? Suppose
x0 is the proportion, then there should be K0 = x0\*N positives. The
probability of the occurrence of the given sample is p =
1-stats::phyper(n-1-a,K0,N-K0,n) Higher p is, more likely the sample
could occur. However, if p\<alpha, we can consider x0 is almost
impossible. Therefore, we estimate the largest K at which p\<alpha and
estimate that the proportion\>=K/N

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai

## Examples

``` r
ps_est_proportion(29)
#> [1] 0.901856
ps_est_proportion(64,N=10000,allowed_error=3,alpha=0.05)
#> [1] 0.8836
ps_est_proportion(100,N=10000,allowed_error=3,alpha=0.01)
#> [1] 0.9034
```
