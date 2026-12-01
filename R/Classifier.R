#' Pre-label a sample of lines with GPT
#'
#' First step in training a classifier. Samples lines from the data, asks GPT
#' which codes apply to each one, and saves the result so a person can correct
#' the labels before passing them to [train_classifier()].
#'
#' @param data A data frame.
#' @param text_column Name of the column with the text.
#' @param codebook_file Path to an XLSX file with columns "code" and "definition".
#' @param n Number of lines to sample.
#' @param output_file Where to save the labels (XLSX).
#' @param batch_size Number of lines sent to GPT in each request.
#' @param seed Optional seed for the sample.
#'
#' @return A data frame with `row`, the text, and a 0/1 column for each code.
#' @export
label_sample <- function(data, text_column, codebook_file, n = 300,
                         output_file = "labels.xlsx", batch_size = 20, seed = NULL) {
  codebook <- readxl::read_excel(codebook_file)
  names(codebook) <- tolower(names(codebook))
  codes <- codebook$code
  codebook_text <- paste0("- ", codes, ": ", codebook$definition, collapse = "\n")

  if (!is.null(seed)) set.seed(seed)
  rows <- sort(sample(nrow(data), min(n, nrow(data))))
  out <- data.frame(row = rows, text = as.character(data[[text_column]][rows]))
  names(out)[2] <- text_column
  for (code in codes) out[[code]] <- 0L

  for (idx in split(seq_along(rows), ceiling(seq_along(rows) / batch_size))) {
    lines <- paste0(seq_along(idx), ". ", out[[text_column]][idx], collapse = "\n")
    prompt <- paste0(
      "Here is a codebook for qualitative coding:\n", codebook_text,
      "\n\nFor each numbered line below, list the codes that apply. Return a JSON object ",
      "where each key is a line number and each value is an array of codes (empty if none).",
      "\n\n", lines
    )
    labels <- tryCatch(call_gpt_json(prompt), error = function(e) {
      warning("Skipping a batch: ", e$message)
      list()
    })
    for (key in names(labels)) {
      i <- idx[as.integer(key)]
      hits <- intersect(labels[[key]], codes)
      if (!is.na(i) && length(hits) > 0) out[i, hits] <- 1L
    }
  }

  writexl::write_xlsx(out, output_file)
  message("Labels saved to '", output_file, "'. Correct the 0/1 columns, then pass the file to train_classifier().")
  out
}

#' Train a BERT classifier on labeled lines
#'
#' Fine-tunes a transformer model (BERT, DeBERTa, etc.) to predict all codes at
#' once, holding out part of the labels to report how well it agrees with them.
#' Needs Python with the `torch` and `transformers` packages, reached through
#' `reticulate`.
#'
#' @param labels A data frame of labeled lines, or a path to an XLSX or CSV file,
#'   such as the corrected output of [label_sample()].
#' @param text_column Name of the column with the text.
#' @param codes Code columns to learn. Defaults to every 0/1 column except `row`.
#' @param model A Hugging Face model name.
#' @param output_dir Folder to save the trained model in.
#' @param holdout Share of lines held out for the agreement check.
#' @param epochs Number of training passes.
#' @param seed Seed for the split and the training.
#'
#' @return Invisibly, a list with `model_dir` and `agreement` (see [compare_codes()]).
#' @export
train_classifier <- function(labels, text_column, codes = NULL,
                             model = "distilbert-base-uncased", output_dir = "classifier",
                             holdout = 0.2, epochs = 3, seed = 1) {
  labels <- read_table(labels)
  if (is.null(codes)) {
    is_code <- vapply(labels, function(x) is.numeric(x) && all(x %in% c(0, 1)), TRUE)
    codes <- setdiff(names(labels)[is_code], "row")
  }

  set.seed(seed)
  test <- sample(nrow(labels), round(nrow(labels) * holdout))
  train <- setdiff(seq_len(nrow(labels)), test)

  bert()$train(
    texts = as.character(labels[[text_column]][train]),
    labels = as.matrix(labels[train, codes]),
    codes = codes,
    model_name = model,
    out_dir = output_dir,
    epochs = epochs,
    seed = seed
  )

  agreement <- NULL
  if (length(test) > 0) {
    predicted <- classify(labels[test, ], text_column, output_dir)
    agreement <- compare_codes(labels[test, ], predicted, codes)
    print(agreement)
  }
  invisible(list(model_dir = output_dir, agreement = agreement))
}

#' Code data with a trained classifier
#'
#' @param data A data frame.
#' @param text_column Name of the column with the text.
#' @param model_dir Folder with a model from [train_classifier()].
#' @param threshold Probability above which a code is applied.
#'
#' @return The data with a 0/1 column for each code.
#' @export
classify <- function(data, text_column, model_dir = "classifier", threshold = 0.5) {
  res <- bert()$predict(as.character(data[[text_column]]), model_dir)
  codes <- unlist(res$codes)
  for (i in seq_along(codes)) {
    data[[codes[i]]] <- as.integer(res$probs[, i] > threshold)
  }
  data
}

#' Compare two sets of codes
#'
#' Reports agreement between two coders (a person and a classifier, or a person
#' and a regex list) for each code.
#'
#' @param human A data frame with the reference codes.
#' @param predicted A data frame with the same rows and the codes to check.
#' @param codes Code columns to compare.
#'
#' @return A data frame with kappa, precision and recall for each code.
#' @export
compare_codes <- function(human, predicted, codes) {
  rows <- lapply(codes, function(code) {
    h <- human[[code]]
    p <- predicted[[code]]
    m <- calculate_metrics(
      sum(p == 1 & h == 1), sum(p == 1 & h == 0),
      sum(p == 0 & h == 1), sum(p == 0 & h == 0),
      c("kappa", "precision", "recall")
    )
    data.frame(code = code, n = length(h), base_rate = mean(h),
               kappa = m$kappa, precision = m$precision, recall = m$recall)
  })
  do.call(rbind, rows)
}

bert <- function() {
  if (!requireNamespace("reticulate", quietly = TRUE)) {
    stop("The classifier needs the reticulate package.")
  }
  if (!reticulate::py_module_available("transformers") || !reticulate::py_module_available("torch")) {
    stop("The classifier needs Python with torch and transformers: pip install torch transformers")
  }
  reticulate::import_from_path("bert", system.file("python", package = "QEPipeline"))
}

read_table <- function(x) {
  if (is.data.frame(x)) return(as.data.frame(x))
  if (tolower(tools::file_ext(x)) == "csv") return(as.data.frame(readr::read_csv(x, show_col_types = FALSE)))
  as.data.frame(readxl::read_excel(x))
}
