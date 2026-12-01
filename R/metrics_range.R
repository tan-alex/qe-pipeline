
#' Estimate the range of classification metrics
#'
#' This function estimates the range (lower, mean, upper) of various classification metrics, including precision, recall, accuracy, FDR, FOR, and kappa.
#'
#' @param tp Integer. Number of true positives.
#' @param fp Integer. Number of false positives.
#' @param fn Integer. Number of false negatives.
#' @param tn Integer. Number of true negatives.
#' @param N Integer. Population size.
#' @param baserate Numeric. Proportion of positives in the population.
#' @param alpha Numeric. Significance level. Default is 0.05.
#' @return A data.frame with four columns: metric, lower, mean, and upper.
#' @examples
#' metrics_range(tp = 50, fp = 10, fn = 5, tn = 100, N = 10000, baserate = 0.1, alpha = 0.05)
#' @export
metrics_range <- function(tp, fp, fn, tn, N, baserate, alpha = 0.05) {
  # Check input validation
  if (!is.numeric(tp) || !is.numeric(fp) || !is.numeric(fn) || !is.numeric(tn) || !is.numeric(N) || !is.numeric(baserate) || !is.numeric(alpha)) {
    stop("All inputs must be numeric.")
  }

  # Define the metrics_from_bFF function
  metrics_from_bFF <- function(baserate, FDR, FOR, metrics = c("precision", "recall", "accuracy", "kappa")) {
    b = baserate
    fp = FDR * b
    tp = b - fp
    fn = FOR * (1 - b)
    tn = 1 - fp - tp - fn
    m = qestats::calculate_metrics(tp, fp, fn, tn, metrics = metrics)

    return(m)
  }

  # Estimate lower, mean, and upper of precision (1 - FDR)
  precision <- qestats::hyper_range(tp, tp + fp, N = N, alpha = alpha)
  FDR <- list(lower = 1 - precision$upper, mean = 1 - precision$mean, upper = 1 - precision$lower)

  # Estimate lower, mean, and upper of 1 - FOR
  one_minus_FOR <- qestats::hyper_range(tn, fn + tn, N = N, alpha = alpha)
  FOR <- list(lower = 1 - one_minus_FOR$upper, mean = 1 - one_minus_FOR$mean, upper = 1 - one_minus_FOR$lower)
  # Estimate lower, mean, and upper of precision (1 - FDR) with half alpha
  precision2 <- qestats::hyper_range(tp, tp + fp, N = N, alpha = alpha/2)
  FDR2 <- list(lower = 1 - precision2$upper, mean = 1 - precision2$mean, upper = 1 - precision2$lower)

  # Estimate lower, mean, and upper of 1 - FOR with half alpha
  one_minus_FOR2 <- qestats::hyper_range(tn, fn + tn, N = N, alpha = alpha/2)
  FOR2 <- list(lower = 1 - one_minus_FOR2$upper, mean = 1 - one_minus_FOR2$mean, upper = 1 - one_minus_FOR2$lower)

  # Find lower, mean, and upper of recall, accuracy, and kappa
  lower_vals <- metrics_from_bFF(baserate, FDR$upper, FOR$upper)
  mean_vals <- metrics_from_bFF(baserate, FDR$mean, FOR$mean)
  upper_vals <- metrics_from_bFF(baserate, FDR$lower, FOR$lower)
  #cat("\nnot 2")

  # Create data frame with results
  results <- data.frame(
    metric = c("precision", "recall", "accuracy", "FDR", "FOR", "kappa"),
    lower = c(precision$lower, lower_vals$recall, lower_vals$accuracy, FDR$lower, FOR$lower, lower_vals$kappa),
    mean = c(precision$mean, mean_vals$recall, mean_vals$accuracy, FDR$mean, FOR$mean, mean_vals$kappa),
    upper = c(precision$upper, upper_vals$recall, upper_vals$accuracy, FDR$upper, FOR$upper, upper_vals$kappa)
  )

  return(results)
}
