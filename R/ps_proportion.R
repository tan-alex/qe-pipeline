#' @title Perfect sample size for proportion test
#' @description Required perfect sample size for passing a proportion test
#' @details
#' Consider a set with N (or infinite) positive and negative elements.
#' Null hypothesis H0: x<=x0,
#' where x is the proportion of positives in the set,
#' and x0 is a proportion value we want to test.
#' This function finds a minimum integer n.
#' If a random sample of size n contains all positive items,
#' then the null hypothesis can be rejected with the significance level alpha.
#' In addition to the perfect sample size, the power and cost of the test are provided.
#' @name ps_proportion
#' @param x0 a proportion value to be tested, x should be in the range between 0.5 and 1
#' @param x1 an alternative proportion value for computing power,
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
#' ps_proportion(0.9)
#' ps_proportion(0.9,N=10000,allowed_error=3,alpha=0.01)
#' ps_proportion(0.9,x1=0.98,N=10000,allowed_error=3,alpha=0.01)
#' @export
### usethis::use_package("stats")
### usethis::use_package("utils")

ps_proportion<-function(x0,x1=0,N=0,allowed_errors=0,alpha=0.05)
{
  if(alpha<0.001|alpha>0.1)
  {
    return(NA)
  }
  if(x0<0.5|x0>=1)
  {
    return(NA)
  }
  a = allowed_errors
  if(N<=0)
  {
    N = 1000000
  }
  K = ceiling(x0*N) # number of positives required in set
  if(K==N)
  {
    return(N)
  }
  if(a>=K*(1-x0))
  {
    return(NA)
  }
  # now compute the min size n, such that
  # p =sum f(n,i) (i=0,..., a)<alpha
  # where f(n,i)=C(K,n-i)*C(N-K,i)/(N,n)
  # the sum is phyper(n-1-a, K, N-K,n)
  # where n>a
  left=a
  right = K
  p=1
  while(left<(right-1))
  {
    n = ceiling((left+right)/2)
    p = 1-stats::phyper(n-1-a,K,N-K,n)
    if(p>alpha)
    {
      left = n
    }else
    {
      right = n
    }
  }
  n = right
  if(x1<=x0||x1>=1)
  {
    x1 = (x0+1)/2
  }

  K1 = x1*N
  power = 1-stats::phyper(n-1-a,K1,N-K1,n)
  cost = n/power
  return(list(n=n,power=power,cost=cost))
}
