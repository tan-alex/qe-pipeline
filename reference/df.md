# Formula data: df

This dataset contains the formulas for range and derive functions

## Usage

``` r
df
```

## Format

A data frame with 22 rows and 12 variables:

- var1:

  name of the first metric

- var2:

  name of the second metric

- var3:

  name of the key metric

- l1:

  lower bound of var1

- u1:

  upper bound of var1

- l2:

  lower bound of var2

- u2:

  upper bound of var2

- l3:

  lower bound of var3

- u3:

  upper bound of var3

- tp:

  formula for tp

- fp:

  formula for fp

- fn:

  formula for fn

## Source

derived formulas

## Examples

``` r
data(df)
head(df)
#>   var1      var2 var3 l1 u1 l2 u2                                       l3
#> 1   b1        b2   tp  0  1  0  1                                        0
#> 2   b1 precision   fn  0  1  0  1                                        0
#> 3   b1    recall   tp  0  1  0  1                                        0
#> 4   b1  accuracy   tp  0  1  0  1                     max(0,b1+accuracy-1)
#> 5   b1       FOR   tp  0  1  0  1                                        0
#> 6   b1     kappa   tp  0  1  0  1 max(0, b1*kappa/(2-2*b1-(1-2*b1)*kappa))
#>                                                    u3           tp
#> 1                                          min(b1,b2)           tp
#> 2                                                1-b1 b1*precision
#> 3                                      min(b1,recall)           tp
#> 4                                                  b1           tp
#> 5                                                  b1           tp
#> 6 min(b1,(2*b1+(1-b1)*kappa)/(2-2*b1-(1-2*b1)*kappa))           tp
#>                fp                                       fn
#> 1           b1-tp                                    b2-tp
#> 2 b1-b1*precision                                       fn
#> 3           b1-tp                          fn=tp/recall-tp
#> 4           b1-tp                         1-b1-accuracy+tp
#> 5           b1-tp                               FOR*(1-b1)
#> 6           b1-tp (2*tp-b1*kappa)/((1-2*b1)*kappa+2*b1)-tp
```
