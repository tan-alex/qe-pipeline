# Baserate estimate

Given the baserate of a sample, estimate the baserate interval of the
population

## Usage

``` r
baserate_est(x0, n, N = 0, alpha = 0.05)
```

## Arguments

- x0:

  a value between 0 and 1, baserate in a sample of size n

- n:

  an integer, perfect sample size

- N:

  population size, default=0 (indicating infinite size)

- alpha:

  significance level, default=0.05, only value between 0.001 and 0.1 is
  accepted.

## Value

an interval of baserate list(min,max)

## Details

Suppose x0 is the baserate in a sample of size n. then assume K0 = x0\*N
positives in the population. we want to find k_min and k_max for which
the probability k_min = qhyper(alpha/2,K0,N-K0,n) the probability k_max
= qhyper(1-alpha/2,K0,N-K0,n) then, x_min = k_min/n, x_max = k_max/n

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai

## Examples

``` r
baserate_est(x0=0.1, n=1000,N=100000, alpha=0.05)
#> $min
#> [1] 0.082
#> 
#> $max
#> [1] 0.119
#> 
```
