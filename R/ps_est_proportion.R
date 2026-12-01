#' @title Perfect sample proportion estimate
#' @description Given a perfect sample size, estimate the minimum proportion
#' @details
#' Consider a set with N (or infinite) positive and negative elements.
#' Suppose a perfect random sample with size n is given,
#' namely, a random sample of size n that are all positives
#' with less than "a=allowed_error" negatives,
#' what would be the proportion of positives in the set?
#' Suppose x0 is the proportion, then there should be K0 = x0*N positives.
#' The probability of the occurrence of the given sample is
#' p = 1-stats::phyper(n-1-a,K0,N-K0,n)
#' Higher p is, more likely the sample could occur.
#' However, if p<alpha, we can consider x0 is almost impossible.
#' Therefore, we estimate the largest K at which p<alpha
#' and estimate that the proportion>=K/N
#' @name ps_est_proportion
#' @param n an integer, perfect sample size
#' @param N population size, default=0 (indicating infinite size)
#' @param allowed_errors maximum number of items that are out of the proportion under consideration
#' @param alpha significance level, default=0.05, only value between 0.001 and 0.1 is accepted.
#' @return
#' a lower bound of the proportion
#'
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai
#' @examples
#' ps_est_proportion(29)
#' ps_est_proportion(64,N=10000,allowed_error=3,alpha=0.05)
#' ps_est_proportion(100,N=10000,allowed_error=3,alpha=0.01)
#' @export

ps_est_proportion<-function(n,N=0,allowed_errors=0,alpha=0.05)
{
  if(alpha<0.001|alpha>0.1)
  {
    return(NA)
  }
  a = allowed_errors
  if(a>=n)
  {
    return(NA)
  }
  if(N<=0)
  {
    N = 1000000
  }
  if(n<1|n>=N)
  {
    return(NA)
  }
  left = 1
  right = N
  x=0
  while(right-left>1)
  {
    K = ceiling((left+right)/2)
    p = 1-stats::phyper(n-1-a,K,N-K,n)
    x = K/N
    if(p<alpha)
    {
      left = K
    }else
    {
      right=K
    }

  }
   return(x)
}
