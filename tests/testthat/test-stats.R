test_that("derive fills in the confusion matrix", {
  m <- derive(list(b1 = 0.1, FDR = 0.05, FOR = 0.05))
  expect_equal(m$tp + m$fp + m$fn + m$tn, 1)
  expect_equal(m$precision, 0.95, tolerance = 1e-5)
  expect_equal(m$baserate, 0.1)
})

test_that("metric_range brackets kappa", {
  r <- metric_range(list(baserate = 0.1, precision = 0.85), "kappa")
  expect_lt(r$min, r$max)
  expect_lte(r$max, 1)
})

test_that("calculate_metrics matches hand calculation", {
  m <- calculate_metrics(50, 10, 5, 435, c("precision", "recall"))
  expect_equal(m$precision, 50 / 60)
  expect_equal(m$recall, 50 / 55)
})

test_that("hyper_range contains the sample proportion", {
  r <- hyper_range(10, 100, 1000)
  expect_lt(r$lower, 0.1)
  expect_gt(r$upper, 0.1)
})

test_that("range_est contains the observed kappa", {
  r <- range_est(list(TP = 50, FP = 10, FN = 5, TN = 435), "kappa", 10000)
  expect_gte(r$x, r$min)
  expect_lte(r$x, r$max)
})

test_that("sample sizes are positive", {
  expect_gt(ps_proportion(0.9)$n, 0)
  expect_gt(ps_kappa(0.8, 0.1)$n, 0)
})

test_that("n_diff_range returns a sample size", {
  n <- n_diff_range(
    cm1 = list(TP = 50, FP = 15, FN = 10, TN = 500),
    cm2 = list(TP = 20, FP = 20, FN = 20, TN = 200),
    metric = "kappa", N = 10000
  )
  expect_gt(n, 0)
})
