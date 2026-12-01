# Estimate Confidence Interval for Proportion of Positives in Population

The \`hyper_range\` function estimates the confidence interval of the
proportion of positives in a population.

## Usage

``` r
hyper_range(n_pos, n, N, alpha = 0.05)
```

## Arguments

- n_pos:

  Integer. Number of positives in the sample.

- n:

  Integer. Sample size.

- N:

  Integer. Population size.

- alpha:

  Numeric. Significance level for the confidence interval. Default is
  0.05.

## Value

A list with three elements:

- lower:

  Lower bound of the confidence interval.

- mean:

  Mean estimate of the proportion of positives.

- upper:

  Upper bound of the confidence interval.

## Examples

``` r
# Example usage:
result <- hyper_range(n_pos = 10, n = 100, N = 1000)
print(result)
#> $lower
#> [1] 0.05
#> 
#> $mean
#> [1] 0.1
#> 
#> $upper
#> [1] 0.162
#> 
```
