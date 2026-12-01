test_that("apply_codes tags matching text", {
  df <- data.frame(text = c("My mom works", "I like trains", "JOB hunting"))
  out <- suppressMessages(apply_codes(df, "text", list(Family = "mom|dad", Work = c("works?", "job"))))
  expect_equal(out$Family, c(1L, 0L, 0L))
  expect_equal(out$Work, c(1L, 0L, 1L))
})

test_that("apply_regexes reads and writes files", {
  dir <- withr::local_tempdir()
  data_file <- file.path(dir, "data.csv")
  dict_file <- file.path(dir, "dict.xlsx")
  out_file <- file.path(dir, "coded.xlsx")
  readr::write_csv(data.frame(text = c("hello friend", "goodbye")), data_file)
  writexl::write_xlsx(data.frame(code = c("Social", "Social"), regex = c("friend", "pal")), dict_file)

  out <- suppressMessages(apply_regexes(data_file, "text", dict_file, out_file))
  expect_equal(out$Social, c(1L, 0L))
  expect_true(file.exists(out_file))
})
