#' @title Baserate estimate
#' @description Given the baserate of a sample, estimate the baserate interval of the population
#' @details
#' Suppose x0 is the baserate in a sample of size n.
#' then assume K0 = x0*N positives in the population.
#' we want to find k_min and k_max for which
#' the probability k_min = qhyper(alpha/2,K0,N-K0,n)
#' the probability k_max = qhyper(1-alpha/2,K0,N-K0,n)
#' then, x_min = k_min/n, x_max = k_max/n

#' @name baserate_est
#' @param x0 a value between 0 and 1, baserate in a sample of size n
#' @param n an integer, perfect sample size
#' @param N population size, default=0 (indicating infinite size)
#' @param alpha significance level, default=0.05, only value between 0.001 and 0.1 is accepted.
#' @return
#' an interval of baserate list(min,max)
#'
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai
#' @examples
#' baserate_est(x0=0.1, n=1000,N=100000, alpha=0.05)
#' @export

baserate_est<-function(x0,n,N=0, alpha=0.05)
{
  if(alpha<0.001|alpha>0.1)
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
  if(x0<=0||x0>=1)
  {
    return(NA)
  }
  K0 = ceiling(x0*N)
  k_min = qhyper(alpha/2,K0,N-K0,n)
  k_max = qhyper(1-alpha/2,K0,N-K0,n)
  x_min = k_min/n
  x_max = k_max/n
  return(list(min=x_min,max=x_max))
}
