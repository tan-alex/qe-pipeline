# Perfect sample size for proportion test

Required perfect sample size for passing a proportion test

## Usage

``` r
ps_proportion(x0, x1 = 0, N = 0, allowed_errors = 0, alpha = 0.05)
```

## Arguments

- x0:

  a proportion value to be tested, x should be in the range between 0.5
  and 1

- x1:

  an alternative proportion value for computing power, should be a value
  between x0 and 1. When the value is outside the range of (x0,1),
  x1=(x0+1)/2 is used.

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

Consider a set with N (or infinite) positive and negative elements. Null
hypothesis H0: x\<=x0, where x is the proportion of positives in the
set, and x0 is a proportion value we want to test. This function finds a
minimum integer n. If a random sample of size n contains all positive
items, then the null hypothesis can be rejected with the significance
level alpha. In addition to the perfect sample size, the power and cost
of the test are provided.

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai

## Examples

``` r
ps_proportion(0.9)
#> $n
#> [1] 29
#> 
#> $power
#> [1] 0.2259307
#> 
#> $cost
#> [1] 128.3579
#> 
ps_proportion(0.9,N=10000,allowed_error=3,alpha=0.01)
#> $n
#> [1] 97
#> 
#> $power
#> [1] 0.2783315
#> 
#> $cost
#> [1] 348.5053
#> 
ps_proportion(0.9,x1=0.98,N=10000,allowed_error=3,alpha=0.01)
#> $n
#> [1] 97
#> 
#> $power
#> [1] 0.8705944
#> 
#> $cost
#> [1] 111.4181
#> 
```
