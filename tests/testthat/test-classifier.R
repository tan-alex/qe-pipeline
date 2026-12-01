test_that("compare_codes reports agreement per code", {
  human <- data.frame(a = c(1, 1, 0, 0), b = c(1, 0, 1, 0))
  out <- compare_codes(human, human, c("a", "b"))
  expect_equal(out$kappa, c(1, 1))
  expect_equal(out$base_rate, c(0.5, 0.5))

  flipped <- data.frame(a = 1 - human$a, b = human$b)
  expect_lt(compare_codes(human, flipped, "a")$kappa, 0)
})

test_that("label_sample turns GPT labels into 0/1 columns", {
  dir <- withr::local_tempdir()
  codebook <- file.path(dir, "codebook.xlsx")
  writexl::write_xlsx(data.frame(code = c("Family", "Work"), definition = c("family", "jobs")), codebook)
  data <- data.frame(text = c("my mom", "my job", "nothing"))

  local_mocked_bindings(call_gpt_json = function(prompt, ...) {
    list("1" = "Family", "2" = c("Work", "Made up"), "3" = character(0))
  })
  out <- suppressMessages(label_sample(data, "text", codebook, n = 3, output_file = file.path(dir, "labels.xlsx")))

  expect_equal(out$Family, c(1L, 0L, 0L))
  expect_equal(out$Work, c(0L, 1L, 0L))
  expect_true(file.exists(file.path(dir, "labels.xlsx")))
})

test_that("classify applies the threshold", {
  local_mocked_bindings(bert = function() list(
    predict = function(texts, model_dir) list(probs = matrix(c(0.9, 0.2, 0.4, 0.6), 2), codes = list("a", "b"))
  ))
  out <- classify(data.frame(text = c("x", "y")), "text")
  expect_equal(out$a, c(1L, 0L))
  expect_equal(out$b, c(0L, 1L))
})
