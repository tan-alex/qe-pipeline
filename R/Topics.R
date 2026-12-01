#' Find topics with LDA
#'
#' Fits a Latent Dirichlet Allocation topic model to a text column. Useful for
#' getting a feel for the data before drafting a codebook, or as extra context
#' for [brainstorm_codes()].
#'
#' @param data A data frame.
#' @param text_column Name of the column with the text.
#' @param k Number of topics.
#' @param n_terms Number of top terms to return for each topic.
#' @param stopwords Words to drop. Defaults to English stopwords.
#' @param seed Optional seed for reproducible topics.
#'
#' @return A list with `terms` (top terms for each topic), `data` (the input with
#'   a `topic` column for each row's most likely topic, `NA` for rows with no
#'   usable words) and `model` (the `topicmodels` fit).
#' @export
lda_topics <- function(data, text_column, k = 5, n_terms = 10,
                       stopwords = tm::stopwords("en"), seed = NULL) {
  for (pkg in c("tm", "topicmodels")) {
    if (!requireNamespace(pkg, quietly = TRUE)) stop("lda_topics() needs the ", pkg, " package.")
  }

  text <- tolower(as.character(data[[text_column]]))
  text[is.na(text)] <- ""
  corpus <- tm::VCorpus(tm::VectorSource(text))
  dtm <- tm::DocumentTermMatrix(corpus, control = list(
    removePunctuation = TRUE,
    removeNumbers = TRUE,
    stopwords = stopwords,
    wordLengths = c(3, Inf)
  ))

  keep <- slam::row_sums(dtm) > 0
  if (sum(keep) < k) stop("Not enough non-empty rows for ", k, " topics.")

  control <- if (is.null(seed)) list() else list(seed = seed)
  model <- topicmodels::LDA(dtm[keep, ], k = k, control = control)

  top <- topicmodels::terms(model, n_terms)
  terms <- data.frame(
    topic = rep(seq_len(k), each = n_terms),
    rank = rep(seq_len(n_terms), k),
    term = as.vector(top)
  )

  data$topic <- NA_integer_
  data$topic[keep] <- unname(topicmodels::topics(model))

  list(terms = terms, data = data, model = model)
}

#' Describe LDA topics as text
#'
#' Turns the top terms from [lda_topics()] into a short description that can be
#' added to the context passed to [brainstorm_codes()].
#'
#' @param topics Output of [lda_topics()].
#' @return A character string.
#' @export
describe_topics <- function(topics) {
  lines <- vapply(split(topics$terms$term, topics$terms$topic), paste, "", collapse = ", ")
  paste0("Topics found with LDA:\n", paste0("Topic ", names(lines), ": ", lines, collapse = "\n"))
}
