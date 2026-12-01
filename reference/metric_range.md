# Derive the Range of a Classification Metric from Known Quantities

Derives the range of a classification metric from a pair of given
metrics. The pair is formed by two of the following metrics, including
baserate (computer positive rate), baserate2 (human positive rate),
precision, recall, accuracy, kappa, false discovery rate (FDR), false
omission rate (FOR). The metrics in the pair and the one that is
specified to compute range needs to be three **independent**
quantities—none of which can be derived from the other two—as inputs,
and it derives the remaining metrics based on their mathematical
relationships.

## Usage

``` r
metric_range(inputs, v)
```

## Arguments

- inputs:

  a list of two classification metrics

- v:

  a metric name for which the range will be computed

## Value

min and max of the range of v

## Details

The mathematical relationships of all metrics in our consideration are
set by the following set of equations:

\# Total sum of all elements in confusion matrix \$\$tp + fp + fn + tn =
1\$\$ \# Base rate (classified positive rate) \$\$baserate = tp + fp\$\$
\# Base rate 2 (actual positive rate) \$\$baserate2 = tp + fn\$\$ \#
Precision (positive predictive value) \$\$precision = tp / baserate\$\$
\# Recall (sensitivity, true positive rate) \$\$recall = tp /
baserate2\$\$ \# Accuracy (correct classifications) \$\$accuracy = tp +
tn\$\$ \# Probability of chance agreement \$\$pc = baserate \*
baserate2 + (1-baserate)(1-baserate2) \$\$ \# Kappa (agreement between
observed and expected accuracy) \$\$kappa = (a-pc) / (1-pc)\$\$ \# False
Discovery Rate (FDR) \$\$FDR = fp / baserate\$\$ \# False Omission Rate
(FOR) \$\$FOR = fn / (1-baserate)\$\$ The above system of equations is
solvable if and only if valid values of three independent metrics are
given as input values. Three metrics are independent if none of them can
be derived from the other two. For example, \\tp, fp, precision\\ are
not independent, because \\precision\\ can be derived from \\tp, fp\\.
The input values may be invalid, making it impossible to solve the
equations.

Even when the three metrics are independent, the solution to the system
may not be unique. For example, given tp, accuracy and kappa, there are
two possible values for most of the other metrics.

In addition to existence and uniqueness of the equations, the output
needs to be valid, i.e., all metrics should be within the expected
range, namely, \[-1,1\] for Cohen's kappa and \[0,1\] for others.

In this function, as input, we further assume that the baserate and
baserate2 are in the range of (0,1/2); and kappa in the range of (0,1).

The range function takes a pair of metrics and determines the range of
another metic.

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai

## Examples

``` r
metric_range(list(baserate=0.1,precision=0.85),"kappa")
#> $min
#> [1] -0.03040541
#> 
#> $max
#> [1] 0.9107143
#> 
```
