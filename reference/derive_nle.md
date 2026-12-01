# Derive Classification Metrics from Known Quantities using nle

Derives a complete set of classification metrics, including true
positive (tp), false positive (fp), false negative (fn), true negative
(tn), baserate (computer positive rate), baserate2 (human positive
rate), precision, recall, accuracy, kappa, false discovery rate (FDR),
false omission rate (FOR), F1 score, Matthews Correlation Coefficient
(MCC), specificity, False Positive Rate (FPR), False Negative Rate
(FNR), and Youden's Index. The function requires three **independent**
quantities—none of which can be derived from the other two—as inputs,
and it derives the remaining metrics based on their mathematical
relationships.

## Usage

``` r
derive_nle(x)
```

## Arguments

- x:

  a list of three independent classification metrics

## Value

list of all classification metrics if input is valid, null otherwise.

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
(FOR) \$\$FOR = fn / (1-baserate)\$\$ \# F1 score (harmonic mean of
precision and recall) \$\$F1 = 2 \* (precision \* recall) / (precision +
recall)\$\$ \# Matthews Correlation Coefficient (MCC) \$\$MCC = \frac{tp
\cdot tn - fp \cdot fn}{\sqrt{(tp + fp)(tp + fn)(tn + fp)(tn + fn)}}\$\$
\# Specificity (true negative rate) \$\$specificity = tn / (tn + fp)\$\$
\# False Positive Rate (FPR) \$\$FPR = fp / (fp + tn)\$\$ \# False
Negative Rate (FNR) \$\$FNR = fn / (fn + tp)\$\$ \# Youden's Index
(balance between sensitivity and specificity) \$\$youden\\index =
recall + specificity - 1\$\$

The above system of equations is solvable if and only if valid values of
three independent metrics are given as input values. Three metrics are
independent if none of them can be derived from the other two. For
example, \\tp, fp, precision\\ are not independent, because
\\precision\\ can be derived from \\tp, fp\\. The input values may be
invalid, making it impossible to solve the equations.

In addition to solving the equations, the output needs to be valid,
i.e., all metrics should be within the expected range. The metrics can
be grouped into two categories based on their ranges:

**Metrics in the range \[0, 1\]**:

- True Positive (tp)

- False Positive (fp)

- False Negative (fn)

- True Negative (tn)

- Precision

- Recall

- Accuracy

- F1 score

- Specificity

- FPR (False Positive Rate)

- FNR (False Negative Rate)

- FDR (False Discovery Rate)

- FOR (False Omission Rate)

**Metrics in the range \[-1, 1\]**:

- MCC (Matthews Correlation Coefficient)

- Kappa

- Youden Index

## References

Shaffer, D. W., & Cai, Z. (2024, November). Perfect Sampling. In
International Conference on Quantitative Ethnography (pp. 40-57). Cham:
Springer Nature Switzerland.

## Author

Zhiqiang Cai

## Examples

``` r
derive_nle(list(tp=0.1,fp=0.01,kappa=0.5))
#> $solution
#> $solution$tp
#> [1] 0.1
#> 
#> $solution$fp
#> [1] 0.01
#> 
#> $solution$fn
#> [1] 0.1377049
#> 
#> $solution$tn
#> [1] 0.7522951
#> 
#> $solution$baserate
#> [1] 0.11
#> 
#> $solution$baserate2
#> [1] 0.2377049
#> 
#> $solution$precision
#> [1] 0.9090909
#> 
#> $solution$recall
#> [1] 0.4206897
#> 
#> $solution$accuracy
#> [1] 0.8522951
#> 
#> $solution$kappa
#> [1] 0.5
#> 
#> $solution$pc
#> [1] 0.7045902
#> 
#> $solution$falsediscovery
#> [1] 0.09090909
#> 
#> $solution$falseomission
#> [1] 0.1547246
#> 
#> $solution$f1_score
#> [1] 0.5752004
#> 
#> $solution$specificity
#> [1] 0.9868817
#> 
#> $solution$fpr
#> [1] 0.01311828
#> 
#> $solution$fnr
#> [1] 0.5793104
#> 
#> $solution$youden_index
#> [1] 0.4075714
#> 
#> 
#> $code
#> [1] 1
#> 
###export # don't export this function
```
