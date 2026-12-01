test_that("lda_topics finds topics and tags rows", {
  skip_if_not_installed("topicmodels")
  skip_if_not_installed("tm")
  df <- data.frame(text = c(
    rep("the robot arm motor battery power", 10),
    rep("my family mother father children home", 10),
    "!!", NA
  ))

  out <- lda_topics(df, "text", k = 2, n_terms = 3, seed = 1)
  expect_equal(nrow(out$terms), 6)
  expect_true(all(is.na(out$data$topic[21:22])))
  expect_equal(length(unique(out$data$topic[1:10])), 1)
  expect_false(out$data$topic[1] == out$data$topic[11])
  expect_match(describe_topics(out), "Topic 1: ")
})
