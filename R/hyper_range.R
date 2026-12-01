#' Estimate Confidence Interval for Proportion of Positives in Population
#'
#' The `hyper_range` function estimates the confidence interval of the proportion of positives in a population.
#'
#' @param n_pos Integer. Number of positives in the sample.
#' @param n Integer. Sample size.
#' @param N Integer. Population size.
#' @param alpha Numeric. Significance level for the confidence interval. Default is 0.05.
#'
#' @return A list with three elements:
#' \describe{
#'   \item{lower}{Lower bound of the confidence interval.}
#'   \item{mean}{Mean estimate of the proportion of positives.}
#'   \item{upper}{Upper bound of the confidence interval.}
#' }
#'
#' @examples
#' # Example usage:
#' result <- hyper_range(n_pos = 10, n = 100, N = 1000)
#' print(result)
#'
#' @export
hyper_range <- function(n_pos, n, N, alpha = 0.05) {
  # Check input
  if (n_pos < 0 || n_pos > n || n > N || alpha <= 0 || alpha >= 1) {
    stop("Invalid input parameters")
  }

  k <- n # Sample size
  q <- n_pos # Sample positives

  # Minimum and maximum possible M values
  n_neg <- n - n_pos
  M_lower <- n_neg
  M_upper <- N - n_pos

  # Calculate p_lower and p_upper
  p_lower <- phyper(q, N - M_lower, M_lower, k)
  p_upper <- 1 - phyper(q, N - M_upper, M_upper, k)

  # Adjust M_lower
  if (p_lower < alpha / 2) {
    left <- M_lower
    right <- M_upper
    while (right - left > 2) {
      M_lower <- ceiling((left + right) / 2)
      p <- phyper(q - 1, N - M_lower, M_lower, k)
      if (p < alpha / 2) {
        left <- M_lower
      } else {
        right <- M_lower
      }
    }
    M_lower <- left
  }

  # Adjust M_upper
  if (p_upper < alpha / 2) {
    left <- M_lower
    right <- M_upper
    while (right - left > 2) {
      M_upper <- ceiling((left + right) / 2)
      p <- 1 - phyper(q - 1, N - M_upper, M_upper, k)
      if (p < alpha / 2) {
        right <- M_upper
      } else {
        left <- M_upper
      }
    }
    M_upper <- right
  }

  lower <- 1 - M_upper / N
  upper <- 1 - M_lower / N
  mean <-ifelse(n>0, n_pos/n,0)

  return(list(lower = lower, mean = mean, upper = upper))
}
