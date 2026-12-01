#' Cluster ENA units with k-means
#'
#' Groups the units of an ENA model by their connection weights or by their
#' position in the ENA space.
#'
#' @param set An ENA set from `rENA::ena.make.set()`.
#' @param k Number of clusters.
#' @param on Cluster on unit `"connections"` (line weights) or `"points"`.
#' @param dims Number of dimensions to use when `on = "points"`.
#' @param nstart Number of random starts for `kmeans()`.
#' @param seed Optional seed for reproducible clusters.
#'
#' @return A data frame with the unit metadata, the first three dimensions and a
#'   `cluster` column. The k-means fit is stored in the `"kmeans"` attribute.
#' @export
cluster_units <- function(set, k = 2, on = c("connections", "points"),
                          dims = 3, nstart = 25, seed = NULL) {
  on <- match.arg(on)
  points <- as.data.frame(set$points)
  is_dim <- vapply(set$points, inherits, TRUE, "ena.dimension")
  is_meta <- vapply(set$points, inherits, TRUE, "ena.metadata")

  if (on == "connections") {
    lw <- set$line.weights
    x <- as.matrix(as.data.frame(lw)[vapply(lw, inherits, TRUE, "ena.co.occurrence")])
  } else {
    x <- as.matrix(points[is_dim][seq_len(min(dims, sum(is_dim)))])
  }

  if (!is.null(seed)) set.seed(seed)
  fit <- stats::kmeans(x, centers = k, nstart = nstart)

  out <- points[is_meta | is_dim]
  out <- out[c(names(points)[is_meta], names(points)[is_dim][1:min(3, sum(is_dim))])]
  out[] <- lapply(out, as.vector)
  out$cluster <- factor(fit$cluster)
  attr(out, "kmeans") <- fit
  out
}

#' Plot clustered ENA units in 3D
#'
#' @param clusters Output of [cluster_units()].
#' @return A plotly figure.
#' @export
plot_clusters <- function(clusters) {
  if (!requireNamespace("plotly", quietly = TRUE)) {
    stop("plot_clusters() needs the plotly package.")
  }
  dims <- setdiff(names(clusters), "cluster")
  dims <- utils::head(dims[grepl("^(SVD|MR)", dims)], 3)
  plotly::plot_ly(
    clusters,
    x = clusters[[dims[1]]], y = clusters[[dims[2]]], z = clusters[[dims[3]]],
    color = ~cluster, colors = "Set1",
    type = "scatter3d", mode = "markers", marker = list(size = 5)
  ) %>%
    plotly::layout(scene = list(
      xaxis = list(title = dims[1]),
      yaxis = list(title = dims[2]),
      zaxis = list(title = dims[3])
    ))
}
