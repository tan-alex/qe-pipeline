# This function belongs in move_nodes.R if to be implemented.

#' Move nodes to the edge of a circle by scaling vertical component - intended to be used for Means Rotation.
#' Creates a circle with a radius equal to the maximum absolute x-coordinate of the nodes, and scales the nodes vertically to land on the circle, holding x-coordinate constant.
#'
#' @param set The ENA set object containing node positions and connections.
#' @param dimension_name_1 The name of the first dimension (e.g., horizontal).
#' @param dimension_name_2 The name of the second dimension (e.g., vertical).
#'
#' @return The modified ENA set with nodes moved to the edge of a circle.
#' @export
move_nodes_to_unit_circle_vertically <- function(set, dimension_name_1, dimension_name_2) {
  #dims <- c(dimension_name_1, dimension_name_2)
  #node_position <- set$rotation$nodes[, ..dims]

  # Compute the radial distance (magnitude) of each node
  radial_distance_list = sqrt(node_position[,1]^2 + node_position[,2]^2)

  # Find the maximum radial distance (this will define the circle's radius)
  max_radial_distance = max(radial_distance_list)

  # For each node, adjust the vertical component to place it on the circle
  for (i in 1:nrow(node_position)) {
    x_val = node_position[i, 1]  # Horizontal value (dimension_name_1)

    if (abs(x_val) <= max_radial_distance) {
      # Calculate the new vertical value using the equation of the circle
      new_y_val = sqrt(max_radial_distance^2 - x_val^2)

      # Preserve the sign of the original y-value to ensure correct quadrant positioning
      original_y_val = node_position[i, 2]
      print(set$rotation$nodes[[dimension_name_2]][i])
      set$rotation$nodes[i, (dimension_name_2) := sign(original_y_val) * new_y_val]
      print(set$rotation$nodes[[dimension_name_2]][i])
    }
  }

  # Compute the node weights to recompute centroids (same as in the given example)
  codeNames = set$rotation$codes
  row_counts = set$connection.counts
  node_weights = data.frame(matrix(0, nrow = nrow(row_counts), ncol = length(codeNames)))

  for (i in 1:(length(codeNames) - 1)) {
    for (j in (i + 1):length(codeNames)) {
      connection_name = paste0(codeNames[i], " & ", codeNames[j])
      x = row_counts[, ..connection_name] / 2
      node_weights[, i] = node_weights[, i] + x
      node_weights[, j] = node_weights[, j] + x
    }
  }

  rs = rowSums(node_weights)
  rs_1 = which(rs != 0)
  node_weights[rs_1, ] = node_weights[rs_1, ] / rs[rs_1]

  # Recompute centroids based on the updated node positions
  print(set$rotation$nodes)
  centroids = as.matrix(node_weights) %*% as.matrix(set$rotation$nodes)
  for (j in 1:ncol(centroids)) {
    set$model$centroids[, j + 1] = centroids[, j]
  }

  return(set)
}
