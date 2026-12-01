test_that("nodes land on the circle and centroids follow", {
  skip_if_not_installed("rENA")
  data("RS.data", package = "rENA")
  codes <- c("Data", "Technical.Constraints", "Performance.Parameters",
             "Client.and.Consultant.Requests", "Design.Reasoning", "Collaboration")
  acc <- rENA::ena.accumulate.data(
    units = RS.data[, c("Condition", "UserName")],
    conversation = RS.data[, c("Condition", "GroupName")],
    codes = RS.data[, codes],
    window.size.back = 4
  )
  set <- rENA::ena.make.set(acc)

  nodes <- as.matrix(as.data.frame(set$rotation$nodes)[-1])
  old <- as.matrix(as.data.frame(set$model$centroids)[-1])
  expect_equal(unname(node_weights(set) %*% nodes), unname(old), tolerance = 1e-8)

  moved <- move_nodes_to_unit_circle_vertically(set)
  nd <- as.data.frame(moved$rotation$nodes)
  r <- sqrt(nd[[2]]^2 + nd[[3]]^2)
  expect_equal(as.numeric(r), rep(max(r), length(r)))
  expect_equal(nd[[2]], as.data.frame(set$rotation$nodes)[[2]])
})
