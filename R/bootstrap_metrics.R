#' @title
#' Estimate confidence interval and standard error of classification metrics from one sample.
#'
#' @description
#' Estimate the confidence interval and standard error of classification metrics from one sample.
#'
#' @details
#' For a sample with a contingency matrix cm,
#' the confidence interval and standard error are
#' estimated using bootstraping method.

#' @name bootstrap_metrics
#' @param cm a list of non-negative values with names TP,FP,FN and TN, contingency matrix for group1
#' @param n_sample the sample size
#' @param metrics a list of metrics whose CI and SE are estimated.
#'    Default=c("b1","b2","precision","recall","accuracy","FDR","FOR","kappa")
#' @param n_set size of the data set,default = 0 (indicating infinite set size)
#' @param n_bootstrap number of bootstrap samples, default=1000
#' @param conf_level significance level,default=0.95
#' @return the values of the metrics, confidence intervals and standard errors
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai
#' @examples
#' bootstrap_metrics(list(TP = 50, FP = 10, FN = 5, TN = 435), n_sample = 500, n_bootstrap = 200)
#' @export
#'
bootstrap_metrics <- function(cm,n_sample,metrics=c("b1","b2","precision","recall","accuracy","FDR","FOR","kappa"),n_set=0, n_bootstrap = 1000, conf_level = 0.95) {
  n1 = cm$TP
  n2 = cm$FP
  n3 = cm$FN
  n4 = cm$TN
  n0 = n1+n2+n3+n4
  if(n0<=0||n1<0||n2<0||n3<0||n4<0)
  {
    return(NA)
  }

  # Function to calculate metrics
  calculate_metrics <- function(n1, n2, n3, n4, metrics) {
    result <- list()
    if(!is.numeric(n1))
    {
      n1=0
    }
    if(!is.numeric(n2))
    {
      n2=0
    }
    if(!is.numeric(n3))
    {
      n3=0
    }
    if(!is.numeric(n4))
    {
      n4=0
    }
    n=n1+n2+n3+n4
    if ("b1" %in% metrics) {
      result$b1 <- (n1 + n2)/n
    }
    if ("b2" %in% metrics) {
      result$b2 <- (n1 + n3)/n
    }
    if ("precision" %in% metrics) {
      result$precision <- ifelse((n1+n2)>0,n1 / (n1 + n2),0)
    }
    if ("recall" %in% metrics) {
      result$recall <- ifelse((n1+n3)>0,n1 / (n1 + n3),0)
    }
    if ("accuracy" %in% metrics) {
      result$accuracy <- (n1 + n4) /n
    }
    if ("FDR" %in% metrics) {
      result$FDR <- ifelse((n1+n2)>0,n2 / (n1 + n2),0)
    }
    if ("FOR" %in% metrics) {
      result$FOR <- ifelse((n3+n4)>0,n3 / (n3 + n4),0)
    }
    if ("kappa" %in% metrics) {
      observed_agreement <- (n1 + n4) / n
      expected_agreement <- (n1/n + n2/n) * (n1/n + n3/n) + (n3/n + n4/n) * (n2/n + n4/n)
      result$kappa <- ifelse(expected_agreement<1, (observed_agreement - expected_agreement) / (1 - expected_agreement),0)
    }

    return(result)
  }

  # Original metrics
  original_metrics <- calculate_metrics(n1, n2, n3, n4, metrics)
  if(n_set>0)
  {
    r = n_set/n0
    if(r>1)
    {
      n1 = ceiling(n1*r)
      n2 = ceiling(n2*r)
      n3 = ceiling(n3*r)
      n4 = ceiling(n4*r)
    }else
    {
      n1 = floor(n1*r)
      n2 = floor(n2*r)
      n3 = floor(n3*r)
      n4 = floor(n4*r)
    }
    if(n_sample>n1+n2+n3+n4)
    {
      n_sample = n1+n2+n3+n4
    }
}
  n = n1 + n2 + n3 + n4

  # Bootstrap samples
  bootstrap_results <- replicate(n_bootstrap, {
    # Resample with replacement
    sample_indices <- sample(1:n, n_sample,replace = (n_set==0))
    n1_boot <- sum(sample_indices <= n1)
    n2_boot <- sum(sample_indices > n1 & sample_indices <= (n1 + n2))
    n3_boot <- sum(sample_indices > (n1 + n2) & sample_indices <= (n1 + n2 + n3))
    n4_boot <- sum(sample_indices > (n1 + n2 + n3))

    # Calculate metrics for bootstrap sample
    calculate_metrics(n1_boot, n2_boot, n3_boot, n4_boot, metrics)
  }, simplify = FALSE)

  # Calculate standard errors and confidence intervals
  se_metrics <- sapply(metrics, function(metric) {
    metric_values <- sapply(bootstrap_results, `[[`, metric)
    sd(metric_values,na.rm=TRUE)
  })

  ci_metrics <- sapply(metrics, function(metric) {
    metric_values <- sapply(bootstrap_results, `[[`, metric)
    alpha <- 1 - conf_level
    lower <- quantile(metric_values, alpha / 2,na.rm=TRUE)
    upper <- quantile(metric_values, 1 - alpha / 2,na.rm=TRUE)
    c(lower, upper)
  })

  return(list(
    original_metrics = original_metrics,
    se_metrics = se_metrics,
    ci_metrics = ci_metrics
  ))
}

