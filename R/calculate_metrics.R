#' Calculate Classification Metrics
#'
#' This function calculates various classification metrics based on the contingency table values.
#'
#' @param n1 Numeric. True Positives (TP).
#' @param n2 Numeric. False Positives (FP).
#' @param n3 Numeric. False Negatives (FN).
#' @param n4 Numeric. True Negatives (TN).
#' @param metrics Character vector. Metrics to calculate. Possible values are "b1", "b2", "precision", "recall", "accuracy", "FDR", "FOR", and "kappa".
#'
#' @return A list with the calculated metrics.
#' @examples
#' calculate_metrics(50, 10, 5, 100, c("precision", "recall", "accuracy"))
#' calculate_metrics(30, 20, 10, 40, c("FDR", "FOR", "kappa"))
#' @export
calculate_metrics <- function(n1, n2, n3, n4, metrics) {
  # Ensure inputs are non-negative integers
  inputs <- list(n1, n2, n3, n4)
  for (i in 1:4) {
    if (!is.numeric(inputs[[i]]) || inputs[[i]] < 0) {
      inputs[[i]] <- 0
    }
  }
  n1 <- inputs[[1]]
  n2 <- inputs[[2]]
  n3 <- inputs[[3]]
  n4 <- inputs[[4]]

  n <- n1 + n2 + n3 + n4
  result <- list()

  if ("b1" %in% metrics) {
    result$b1 <- (n1 + n2) / n
  }
  if ("b2" %in% metrics) {
    result$b2 <- (n1 + n3) / n
  }
  if ("precision" %in% metrics) {
    result$precision <- ifelse((n1 + n2) > 0, n1 / (n1 + n2), 0)
  }
  if ("recall" %in% metrics) {
    result$recall <- ifelse((n1 + n3) > 0, n1 / (n1 + n3), 0)
  }
  if ("accuracy" %in% metrics) {
    result$accuracy <- (n1 + n4) / n
  }
  if ("FDR" %in% metrics) {
    result$FDR <- ifelse((n1 + n2) > 0, n2 / (n1 + n2), 0)
  }
  if ("FOR" %in% metrics) {
    result$FOR <- ifelse((n3 + n4) > 0, n3 / (n3 + n4), 0)
  }
  if ("kappa" %in% metrics) {
    observed_agreement <- (n1 + n4) / n
    expected_agreement <- ((n1 + n2) * (n1 + n3) + (n3 + n4) * (n2 + n4)) / (n * n)
    result$kappa <- ifelse(expected_agreement < 1, (observed_agreement - expected_agreement) / (1 - expected_agreement), 0)
  }

  return(result)
}
