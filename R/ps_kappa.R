#' @title Perfect sample size for kappa test
#' @description Required perfect sample size for passing a kappa test
#' @details
#' Consider a set with N (or infinite) positive and negative elements.
#' Suppose the base rate of a classifier b is known.
#' We want to test the hypothesis
#' Null hypothesis H0: kappa<=kappa0,
#' where kappa is the Cohen's kappa of the classifier.
#' This function finds a minimum random sample size n
#' for which if there are no more than "a=allowed_errors" disagreement,
#' the null hypothesis H0 can be rejected.
#' In addition to the perfect sample size n, the power and cost will be provided.

#' @name ps_kappa
#' @param kappa0 a kappa value to be tested, x should be in the range between 0 and 1
#' @param kappa1 an alternative proportion value for computing power,
#'            should be a value between x0 and 1.
#'            When the value is outside the range of (x0,1), x1=(x0+1)/2 is used.
#' @param N population size, default=0 (indicating infinite size)
#' @param allowed_errors maximum number of items that are out of the proportion under consideration
#' @param alpha significance level, default=0.05, only value between 0.001 and 0.1 is accepted.
#' @return
#' n: perfect sample size
#' power: power of the test
#' cost: cost of the test
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai
#' @examples
#' ps_kappa(0.65,baserate=0.1)
#' ps_kappa(0.65, baserate=0.12,N=10000,allowed_error=3,alpha=0.01)
#' @export


ps_kappa<-function(kappa0,baserate,N=0,allowed_errors=0,alpha=0.05)
{
  if(alpha<0.001|alpha>0.1)
  {
    return(NA)
  }
  if(kappa0<=0|kappa0>=1)
  {
    return(NA)
  }
  a = allowed_errors
  if(N<=0)
  {
    N = 1000000
  }
  # for the given baserate and kappa, we need to determine the range of accuracy
  try_accuracy =  tryCatch({
    result <- qestats::range(list(baserate=baserate,kappa=kappa0),"accuracy") # Main computation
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
  a_max = accuracy$max
  a_ps = ps_proportion(a_max,N=N,allowed_errors = allowed_errors,alpha=alpha)
  return(a_ps)
}
