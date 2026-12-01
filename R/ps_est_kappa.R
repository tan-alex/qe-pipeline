#' @title Perfect sample for kappa estimate
#' @description Estimate minimum kappa for given perfect sample
#' @details
#' Consider a set with N (or infinite) positive and negative elements.
#' Suppose the base rate of a classifier b is known, and we
#' got a random perfect sample of size n,
#' with not more than a = allowed_errors,
#' this function finds a minimum kappa.

#' @name ps_est_kappa
#' @param n an integer, perfect sample size
#' @param baserate classifer base rate
#' @param N population size, default=0 (indicating infinite size)
#' @param allowed_errors maximum number of items that are out of the proportion under consideration
#' @param alpha significance level, default=0.05, only value between 0.001 and 0.1 is accepted.
#' @return
#' a lower bound of kappa
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai
#' @examples
#' ps_est_kappa(100,baserate=0.1)
#' ps_est_kappa(100, baserate=0.12,N=10000,allowed_error=3,alpha=0.01)
#' @export


ps_est_kappa<-function(n,baserate,N=0,allowed_errors=0,alpha=0.05)
{
  if(alpha<0.001|alpha>0.1)
  {
    return(NA)
  }

  a = allowed_errors
  if(N<=0)
  {
    N = 1000000
  }
  if(n<=1|n>=N)
  {
    return(NA)
  }
  try_accuracy =  tryCatch({
    result <- qestats::ps_est_proportion(n,N=N,allowed_errors = allowed_errors,alpha=alpha) # Main computation
    list(value = result, error = NULL)  # Wrap successful result
  },
  error = function(e) {
    # Extract custom error attributes if present
    error_code <- if (!is.null(e$code)) e$code else "UNKNOWN"
    error_value <- if (!is.null(e$value)) e$value else NA
    list(value = NULL, error = list(message = e$message, code = error_code, value = error_value))
  })

  accuracy <- try_accuracy$value
  if(is.null(accuracy))
  {
    stop(structure(list(message = "Accuracy cannot be determined", code = "E001", value = c(baserate,kappa0)),
                   class = c("custom_error", "error", "condition")))
  }
  # this accuracy is the lower bound accuracy for the given perfect sample
  try_kappa_range = tryCatch({
    result <- qestats::range(list(baserate=baserate,accuracy=accuracy),"kappa") # Main computation
    list(value = result, error = NULL)  # Wrap successful result
  },
  error = function(e) {
    # Extract custom error attributes if present
    error_code <- if (!is.null(e$code)) e$code else "UNKNOWN"
    error_value <- if (!is.null(e$value)) e$value else NA
    list(value = NULL, error = list(message = e$message, code = error_code, value = error_value))
  })
  kappa_range = try_kappa_range$value
  if(is.null(kappa_range))
  {
    stop(structure(list(message = "Kappa range cannot be determined", code = "E002", value = c(baserate,accuracy)),
                   class = c("custom_error", "error", "condition")))
  }
  # return the low bound of the kappa range
  return(kappa_range$min)
}
