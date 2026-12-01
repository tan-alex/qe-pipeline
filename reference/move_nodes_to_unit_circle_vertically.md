# Move ENA nodes onto a circle

Intended for means-rotated models. Draws a circle whose radius is the
largest node distance from the origin, then moves each node vertically
onto the circle, keeping its x coordinate. Centroids are recomputed from
the new node positions.

## Usage

``` r
move_nodes_to_unit_circle_vertically(
  set,
  dimension_name_1 = NULL,
  dimension_name_2 = NULL
)
```

## Arguments

- set:

  An ENA set from \`rENA::ena.make.set()\`.

- dimension_name_1:

  The horizontal dimension (default: the first one).

- dimension_name_2:

  The vertical dimension (default: the second one).

## Value

The ENA set with moved nodes and updated centroids.
