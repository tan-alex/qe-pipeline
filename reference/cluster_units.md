# Cluster ENA units with k-means

Groups the units of an ENA model by their connection weights or by their
position in the ENA space.

## Usage

``` r
cluster_units(
  set,
  k = 2,
  on = c("connections", "points"),
  dims = 3,
  nstart = 25,
  seed = NULL
)
```

## Arguments

- set:

  An ENA set from \`rENA::ena.make.set()\`.

- k:

  Number of clusters.

- on:

  Cluster on unit \`"connections"\` (line weights) or \`"points"\`.

- dims:

  Number of dimensions to use when \`on = "points"\`.

- nstart:

  Number of random starts for \`kmeans()\`.

- seed:

  Optional seed for reproducible clusters.

## Value

A data frame with the unit metadata, the first three dimensions and a
\`cluster\` column. The k-means fit is stored in the \`"kmeans"\`
attribute.
