#' Move ENA nodes onto a circle
#'
#' Intended for means-rotated models. Draws a circle whose radius is the largest
#' node distance from the origin, then moves each node vertically onto the circle,
#' keeping its x coordinate. Centroids are recomputed from the new node positions.
#'
#' @param set An ENA set from `rENA::ena.make.set()`.
#' @param dimension_name_1 The horizontal dimension (default: the first one).
#' @param dimension_name_2 The vertical dimension (default: the second one).
#'
#' @return The ENA set with moved nodes and updated centroids.
#' @export
move_nodes_to_unit_circle_vertically <- function(set, dimension_name_1 = NULL, dimension_name_2 = NULL) {
  nodes <- as.data.frame(set$rotation$nodes)
  dims <- names(nodes)[-1]
  if (is.null(dimension_name_1)) dimension_name_1 <- dims[1]
  if (is.null(dimension_name_2)) dimension_name_2 <- dims[2]

  x <- nodes[[dimension_name_1]]
  y <- nodes[[dimension_name_2]]
  r <- max(sqrt(x^2 + y^2))
  nodes[[dimension_name_2]] <- ifelse(y < 0, -1, 1) * sqrt(r^2 - x^2)

  weights <- node_weights(set)
  centroids <- weights %*% as.matrix(nodes[dims])

  set$rotation$nodes <- data.table::as.data.table(nodes)
  for (d in dims) {
    set$model$centroids[[d]] <- centroids[, d]
  }
  set
}

node_weights <- function(set) {
  codes <- set$rotation$codes
  counts <- as.data.frame(set$connection.counts)
  w <- matrix(0, nrow(counts), length(codes))

  for (i in 1:(length(codes) - 1)) {
    for (j in (i + 1):length(codes)) {
      x <- counts[[paste(codes[i], "&", codes[j])]] / 2
      w[, i] <- w[, i] + x
      w[, j] <- w[, j] + x
    }
  }

  rs <- rowSums(w)
  w[rs > 0, ] <- w[rs > 0, ] / rs[rs > 0]
  w
}
