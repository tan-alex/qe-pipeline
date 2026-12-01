test_that("call_gpt needs a key", {
  withr::local_envvar(OPENAI_API_KEY = "")
  expect_error(call_gpt("hi"), "API key not found")
})

test_that("parse_named_list reads codes and regexes", {
  out <- parse_named_list('{"Family": ["mother", "father"], "Work": "job", " ": "x"}')
  expect_equal(names(out), c("Family", "Work"))
  expect_equal(out$Family, c("mother", "father"))
  expect_equal(out$Work, "job")
})

test_that("parse_named_list rejects non-objects", {
  expect_error(parse_named_list("not json"), "Could not parse")
  expect_error(parse_named_list('["a", "b"]'), "JSON object")
})
