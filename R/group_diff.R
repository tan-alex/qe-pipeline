#' @title
#' Estimate p-value of a metric for from two group samples
#'
#' @description
#' Estimate p-value of a metric for from two group samples
#'
#' @details
#' For two group samples with contingency matrix cm1, cm2,
#' estimate the p-value using Welch t-test.
#'

#' @name p_diff
#' @param cm1 a list of non-negative values with names TP,FP,FN and TN, contingency matrix for group1
#' @param cm2 a list of non-negative values with names TP,FP,FN and TN, contingency matrix for group2
#' @param n_sample the sample size. Default=0,
#'    indicating sum of the size of cm1 and cm2.
#' @param metric a metric for p-value computation
#' @param n_set size of the data set,default = 0 (indicating infinite set size)
#' @param n_bootstrap number of bootstrap samples, default=1000
#' @param alpha significance level,default=0.05
#' @return the p-values of the metric,
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai
#' @export
#'
#'
p_diff<-function(cm1,cm2,n_sample=0,metric,n_set=0,n_bootstrap = 1000,alpha=0.05)
{
  n1 = cm1$TP+cm1$FP+cm1$FN+cm1$TN
  n2 = cm2$TP+cm2$FP+cm2$FN+cm2$TN
  n0 = n1+n2
  if(n_sample==0)
  {
    n_sample=n0
  }
  r = n_sample/n0
  if(r<1)
  {
    r=1
  }
  n1 = floor(n1*r)
  n2 = floor(n2*r)
  n_set_1 = floor(n_set*n1/(n1+n2))
  n_set_2 = floor(n_set*n2/(n1+n2))
  x1 = qestats::bootstrap_metrics (cm1, n1,metric, n_set_1,n_bootstrap, conf_level = 1-alpha)
  x2 = qestats::bootstrap_metrics (cm2, n2,metric,n_set_2, n_bootstrap, conf_level = 1-alpha)
  m1 =  x1$original_metrics[[metric]]
  m2 = x2$original_metrics[[metric]]
  s1 = x1$se_metrics[[metric]]
  s2 = x2$se_metrics[[metric]]
  # cat("\nm1=",m1,", m2=",m2,", s1=",s1, ", s2=", s2, ", n=", n_bootstrap)
  comp = compare_metrics(m1,m2,s1,s2,n_bootstrap,n_bootstrap)
  # cat("\n")
  # print(comp)
  comp$p_value
}
#' @title
#' Estimate p-value of a metric for from two group samples
#'
#' @description
#' Estimate p-value of a metric for from two group samples
#'
#' @details
#' For two group samples with contingency matrix cm1, cm2,
#' estimate the p-value using Welch t-test.
#'


#' @title
#' Estimate the minimum n at which a metric may be significantly different
#'
#' @description
#' Estimate the minimum n at which a metric may be significantly different
#'
#' @details
#' For two group samples with contingency matrix cm1, cm2,
#' estimate the minimum n at which the p-value using Welch t-test is small enough.
#'

#' @name n_diff
#' @param cm1 a list of non-negative values with names TP,FP,FN and TN, contingency matrix for group1
#' @param cm2 a list of non-negative values with names TP,FP,FN and TN, contingency matrix for group2
#' @param metric a metric for p-value computation
#' @param n_set size of the data set
#' @param n_bootstrap number of bootstrap samples, default=1000
#' @param alpha significance level,default=0.05
#' @return the minimum n
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai

#' @export
#'
n_diff<-function(cm1,cm2,metric,n_set,n_bootstrap = 1000,alpha=0.05)
{
  n = sum(unlist(cm1))+sum(unlist(cm2))
  p0 = qestats::p_diff(cm1,cm2,n,metric,n_set,n_bootstrap,alpha)
  if(p0<alpha) # metric are already different for the two groups
  {
    return(n)
  }
  if(n_set>0)
  {
    if(n_set<=n)
    {
      return(n_set)
    }else
    {
      p1 = qestats::p_diff(cm1,cm2,n_set,metric,n_set,n_bootstrap,alpha)
      if(p1>=alpha) # never different
      {
        return(n_set)
      }
    }
  }
  # find the left and right
  left = n
  right = n_set
  if(n_set==0)
  {
    right=left
    while(p0>=alpha)
    {
      left = right
      right = 2*right
      p0 = qestats::p_diff(cm1,cm2,right,metric,n_set,n_bootstrap,alpha)
      #cat("\nleft=",left,", right=",right, ", p=",p0)
    }
  }
  # search the min n
  while(right-left>1)
  {
    m = ceiling((right+left)/2)
    p0 = qestats::p_diff(cm1,cm2,m,metric,n_set,n_bootstrap,alpha)
    #cat("\nm=",m,", p=",p0)
    if(p0>=alpha)
    {
      left = m
    }else
    {
      right = m
    }
  }
  return(ceiling((left+right)/2))
}
compare_metrics <- function(m1, m2, s1, s2, n1, n2, tol = 1e-9) {
  # Check for the edge case where means are almost equal
  if (abs(m1 - m2) < tol) {
    return(1.0)  # p-value is 1 when there is no significant difference in means
  }

  # Check for the edge case where standard errors are almost zero
  if (abs(s1) < tol && abs(s2) < tol) {
    if (abs(m1 - m2) >= tol) {
      return(0.0)  # p-value is 0 when there is no variability but means are different
    } else {
      return(1.0)  # p-value is 1 when there is no variability and means are almost equal
    }
  }
  #cat("\nm1=",m1,", m2=",m2,", s1=",s1, ", s2=", s2, ", n=", n_bootstrap)

  # Calculate the t-statistic
  t_stat <- (m1 - m2) / sqrt(s1^2 + s2^2)

  # Calculate the degrees of freedom for Welch's t-test
  df <- (s1^2 + s2^2)^2 / ((s1^2)^2 / (n1 - 1) + (s2^2)^2 / (n2 - 1))
  # cat("\ndf=",df)
  # Calculate the p-value
  p_value <- 2 * pt(-abs(t_stat), df)
  # cat("\n p=",p_value)

  return(list(t_stat = t_stat, df = df, p_value = p_value))
}
