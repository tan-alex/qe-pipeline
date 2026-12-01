# Find topics with LDA

Fits a Latent Dirichlet Allocation topic model to a text column. Useful
for getting a feel for the data before drafting a codebook, or as extra
context for \[brainstorm_codes()\].

## Usage

``` r
lda_topics(
  data,
  text_column,
  k = 5,
  n_terms = 10,
  stopwords = tm::stopwords("en"),
  seed = NULL
)
```

## Arguments

- data:

  A data frame.

- text_column:

  Name of the column with the text.

- k:

  Number of topics.

- n_terms:

  Number of top terms to return for each topic.

- stopwords:

  Words to drop. Defaults to English stopwords.

- seed:

  Optional seed for reproducible topics.

## Value

A list with \`terms\` (top terms for each topic), \`data\` (the input
with a \`topic\` column for each row's most likely topic, \`NA\` for
rows with no usable words) and \`model\` (the \`topicmodels\` fit).
