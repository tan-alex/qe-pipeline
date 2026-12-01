rs_set <- function() {
  data("RS.data", package = "rENA")
  codes <- c("Data", "Technical.Constraints", "Performance.Parameters",
             "Client.and.Consultant.Requests", "Design.Reasoning", "Collaboration")
  acc <- rENA::ena.accumulate.data(
    units = RS.data[, c("Condition", "UserName")],
    conversation = RS.data[, c("Condition", "GroupName")],
    codes = RS.data[, codes],
    window.size.back = 4
  )
  rENA::ena.make.set(acc)
}

test_that("cluster_units clusters on connections and points", {
  skip_if_not_installed("rENA")
  set <- rs_set()

  a <- cluster_units(set, k = 3, seed = 1)
  expect_equal(nrow(a), nrow(set$points))
  expect_equal(nlevels(a$cluster), 3)
  expect_true(all(c("UserName", "Condition", "SVD1", "SVD3") %in% names(a)))

  b <- cluster_units(set, k = 2, on = "points", dims = 2, seed = 1)
  expect_equal(ncol(attr(b, "kmeans")$centers), 2)
  expect_identical(cluster_units(set, k = 2, seed = 5)$cluster, cluster_units(set, k = 2, seed = 5)$cluster)
})

test_that("plot_clusters returns a plotly figure", {
  skip_if_not_installed("rENA")
  skip_if_not_installed("plotly")
  expect_s3_class(plot_clusters(cluster_units(rs_set(), seed = 1)), "plotly")
})
