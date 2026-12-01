#' @title
#' Sample Size Estimation for Group Metric Differences
#'
#' @description
#' Estimate the sample size needed to detect a difference in the metric between two groups.
#' @details
#' For a sample with two contingency matrices cm1 and cm2 for two groups,
#' estimate the required sample size that a specific metric could be
#' different for the two groups

#' @name N_Diff
#' @param cm1 a list of integers with names TP,FP,FN and TN, contingency matrix for group1
#' @param cm2 a list of integers with names TP,FP,FN and TN, contingency matrix for group2
#' @param metric the name of a metric
#' @param N the population size
#' @param d overlap proportion, default=0.1
#' @param alpha significance level,default=0.05
#' @return the required sample size
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai
#' @examples
#' N_Diff(cm1 = list(TP=50,FP = 15,N = 10,TN = 500),cm2 = list(TP = 20,FP = 20, FN = 20, TN = 200),metric="kappa",N=10000,alpha=0.05)
#' @export
#'
N_Diff<-function(cm1,cm2,metric,N, d=0.1,alpha=0.05)
{
  metrics = c("b1",
              "b2",
              "precision",
              "recall",
              "accuracy",
              "FDR",
              "FOR",
              "kappa")
  if(!metric %in% metrics)
  {
    return(NA)
  }
  n1 = sum(unlist(cm1))
  n2 = sum(unlist(cm2))
  n = n1+n2
  max_N = N
  x_max = N/n
  r1 = qestats::range_est(cm1,metric,N,alpha)
  r2 = qestats::range_est(cm2,metric,N,alpha)
  # already diff
  if(interval_overlap(r1,r2)<d)
  {
    return(n)
  }
  cm1_max = lapply(cm1,function(x) floor(x*x_max))
  cm2_max = lapply(cm2,function(x) floor(x*x_max))
  r1 = qestats::range_est(cm1_max,metric,N,alpha)
  r2 = qestats::range_est(cm2_max,metric,N,alpha)
  # never diff
  if(interval_overlap(r1,r2)>d)
  {
    return(N)
  }
  # binary search for x_n
  left = 1
  right = x_max
  while(right-left>1/n)
  {
    x_mid = (left+right)/2
    cm1_mid = lapply(cm1,function(x) floor(x*x_mid))
    cm2_mid = lapply(cm2,function(x) floor(x*x_mid))
    r1 = qestats::range_est(cm1_mid,metric,N,alpha)
    r2 = qestats::range_est(cm2_mid,metric,N,alpha)
    # no overlap
    if(interval_overlap(r1,r2)<d)
    {
      right=x_mid
    }else
    {
      left = x_mid
    }
  }
  return(ceiling(n*(right+left)/2))
}
interval_overlap<-function(r1,r2)
{
  span = min(r1$max-r1$min,r2$max-r2$min)
  overlap = min(r1$max,r2$max) - max(r1$min,r2$min)
  if(overlap<=0)
  {
    return(0)
  }else
  {
    return(overlap/span)
  }
}
