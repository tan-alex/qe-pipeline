#' @title
#' Estimate the Range of a Statistic from a Sample Contingency Matrix
#'
#' @description
#' Estimate the range of a classification metric from a sample contingency matrix.
#' @details
#' The sample contingency matrix is given as raw counts, TP, FP, FN and TN.
#' The sample size n = TP+FP+FN+TN.
#' The range of a specific classification metric, including
#' baserate of the classifier b1, actual base rate b2, precision, recall, accuracy,
#' FDR, FOR and kappa.
#' To estimate the range of a specific metric, we first estimate
#' the range of b1 and b2, then for each given pair of b1 and b2, we estimate
#' the range of tp (true positives). The range of the specific metric is estimated
#' as the minimum and the maximum of the metric in the estimated ranges of b1, b2 and tp.

#' @name range_est
#' @param cm a list of integers with names TP,FP,FN and TN
#' @param metric the name of a metric
#' @param N the population size
#' @param alpha significance level,default=0.05
#' @return min, max and the sample value x of the range of the metric
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai
#' @examples
#' range_est(cm=list(TP=20,FP=5,FN=2,TN=85),metric="kappa",N=10000,alpha=0.05)
#' @export
range_est<-function(cm,metric,N,alpha=0.05)
{
  x = statistic_cm(cm,metric)
  n = sum(unlist(cm))
  B1_range = range_B(cm$TP+cm$FP,n,N,alpha)
  B2_range = range_B(cm$TP+cm$FN,n,N,alpha)
  if(metric=="b1"||metric=="baserate")
  {
    return(list(min=B1_range$min/n,max=B1_range$max/n,x=x))
  }else if(metric=="b2"||metric=="baserate2")
  {
    return(list(min=B2_range$min/n,max=B2_range$max/n,x=x))
  }else
  {
  max = search_BBP(B1_range,B2_range,cm$TP,n,N,metric,"max",alpha)
  min = search_BBP(B1_range,B2_range,cm$TP,n,N,metric,"min",alpha)
  return(list(max=max,min=min,x=x))
  }
}
statistic_formulas<-function()
{
  formulas = list()
  formulas["b1"] = "tp+fp"
  formulas["b2"] = "tp+fn"
  formulas["baserate"] = "tp+fp"
  formulas["baserate2"] = "tp+fn"
  formulas["precision"] = "tp/(tp+fp)"
  formulas["recall"] = "tp/(tp+fn)"
  formulas["accuracy"] = "tp+tn"
  formulas["FDR"] = "fp/(tp+fp)"
  formulas["FOR"] = "fn/(tn+fn)"
  formulas["kappa"] = "(tp+tn-(tp+fp)*(tp+fn)-(tn+fn)*(tn+fp))/(1-(tp+fp)*(tp+fn)-(tn+fp)*(tn+fn))"
  formulas
}
statistic_cm<-function(confusion_matrix,statistic_name)
{
  formulas = statistic_formulas()
  if(!statistic_name %in% names(formulas))
  {
    stop("error: statistic not in formulas.")
  }
  cm = confusion_matrix
  n = cm$TP+cm$FP+cm$FN+cm$TN
  tp = cm$TP/n
  fp = cm$FP/n
  fn = cm$FN/n
  tn = cm$TN/n
  env = list(tp=tp,fp=fp,fn=fn,tn=tn)
  eval(parse(text = formulas[[statistic_name]]), envir = env)
}
estimate_sample_positive_count_range<-function(positive_count,sample_size,test_set_size,alpha=0.05)
{
  p = positive_count
  n = sample_size
  if(n<=0||p>=n)
  {
    return(NA)
  }
  N1 = test_set_size
  if(n>=N1)
  {
    return(NA)
  }
  x = p/n
  K = ceiling(x*N1)
  k_min = stats::qhyper(alpha/2,K,N1-K,n)
  k_max = stats::qhyper(1-alpha/2,K,N1-K,n)
  return(list(min=k_min,max=k_max))
}
range_B<-function(B,n,N,alpha=0.05)
{
  N = test_size
  b_range = estimate_sample_positive_count_range(B,n,N,alpha)
  return(b_range)
}
range_TP<-function(B1,B2,TP,n,N,alpha=0.05)
{
  # Assume population
  N_TP = N*TP/n
  #
  TPmax = min(B1,B2,N_TP) # maximum sample tp value
  M = N_TP
  p_max = stats::phyper(TPmax,M,N-M,n)
  # for each x=0,1,..., TPmax
  # the probability is phyper(x,M,N-M,n)/p_max
  # need to finc xmin, xmax, such that phyper(xmin,M,N-M,n)/p_max<alpha/2
  # and phyper(xmax,M,N-M,n)/p_max<1-alpha/2
  # that is, phyper(xmin,M,N-M,n)<p_max*alpha/2
  # and phyper(xmax,M,N-M,n)<(1-alpha/2)*p_max
  # thus
  x_min = stats::qhyper(p_max*alpha/2,M,N-M,n)
  x_max = stats::qhyper((1-alpha/2)*p_max,M,N-M,n)
  list(min=x_min,max=x_max)
}
search_BBP<-function(B1_range,B2_range,TP,n,test_size,statistic_name,type="max",alpha=0.05)
{
  # ternary search in baserate for max
  left =B1_range$min
  right = B1_range$max
  v_left = search_bBP(left,B2_range,TP,n,test_size,statistic_name,type)
  v_right = search_bBP(right,B2_range,TP,n,test_size,statistic_name,type)
  while(right-left>1)
  {
    if(right-left==1)
    {

      if(type=="max")
      {
        return(max(v_left,v_right))
      }else
      {
        return(min(v_left,v_right))
      }
    }else if(right-left==2)
    {
      mid = left+1
      v_mid = search_bBP(mid,B2_range,TP,n,test_size,statistic_name,type)
      if(type=="max")
      {
        return(max(v_left,v_right,v_mid))
      }else
      {
        return(min(v_left,v_right,v_mid))
      }
    }else
    {
      mid_left = left + floor((right-left)/3)
      mid_right = right - floor((right-left)/3)
      v_mid_left = search_bBP(mid_left,B2_range,TP,n,test_size,statistic_name,type)
      v_mid_right = search_bBP(mid_right,B2_range,TP,n,test_size,statistic_name,type)
      if(type=="max")
      {
        if(v_mid_left>v_mid_right)
        {
          right = mid_right
          v_right = v_mid_right
        }else
        {
          left = mid_left
          v_left = v_mid_left
        }
      }else
      {
        if(v_mid_left<v_mid_right)
        {
          right = mid_right
          v_right = v_mid_right
        }else
        {
          left= mid_left
          v_left = v_mid_left
        }
      }
    }
  }
}
search_bBP<-function(b1,B2_range,TP,n,test_size,statistic_name,type="max",alpha=0.05)
{
  # ternary search in baserate for max
  left =B2_range$min
  right = B2_range$max
  v_left = search_bbP(b1,left,TP,n,test_size,statistic_name,type)
  v_right = search_bbP(b1,right,TP,n,test_size,statistic_name,type)
  while(right-left>1)
  {
    if(right-left==1)
    {

      if(type=="max")
      {
        return(max(v_left,v_right))
      }else
      {
        return(min(v_left,v_right))
      }
    }else if(right-left==2)
    {
      mid = left+1
      v_mid = search_bbP(b1,mid,TP,n,test_size,statistic_name,type)
      if(type=="max")
      {
        return(max(v_left,v_right,v_mid))
      }else
      {
        return(min(v_left,v_right,v_mid))
      }
    }else
    {
      mid_left = left + floor((right-left)/3)
      mid_right = right - floor((right-left)/3)
      v_mid_left = search_bbP(b1,mid_left, TP,n,test_size,statistic_name,type)
      v_mid_right = search_bbP(b1,mid_right,TP,n,test_size,statistic_name,type)
      if(type=="max")
      {
        if(v_mid_left>v_mid_right)
        {
          right = mid_right
          v_right = v_mid_right
        }else
        {
          left = mid_left
          v_left = v_mid_left
        }
      }else
      {
        if(v_mid_left<v_mid_right)
        {
          right = mid_right
          v_right = v_mid_right
        }else
        {
          left = mid_left
          v_left = v_mid_left
        }
      }
    }
  }
}

search_bbP<-function(b1,b2,TP,n,test_size,statistic_name,type="max",alpha=0.05)
{
  # ternary search in baserate for max

  TP_range = range_TP(b1,b2,TP,n,test_size)

  left =TP_range$min
  right = TP_range$max
  v_left = compute_statistic(b1,b2,left,n,statistic_name)
  v_right = compute_statistic(b1,b2,right,n,statistic_name)
  while(right-left>1)
  {
    if(right-left==1)
    {
      if(type=="max")
      {
        return(max(v_left,v_right))
      }else
      {
        return(min(v_left,v_right))
      }
    }else if(right-left==2)
    {
      mid = left+1
      v_mid = compute_statistic(b1,b2,mid,n,statistic_name)
      if(type=="max")
      {
        return(max(v_left,v_right,v_mid))
      }else
      {
        return(min(v_left,v_right,v_mid))
      }
    }else
    {
      mid_left = left + floor((right-left)/3)
      mid_right = right - floor((right-left)/3)
      v_mid_left = compute_statistic(b1,b2,mid_left,n,statistic_name)
      v_mid_right = compute_statistic(b1,b2,mid_right,n,statistic_name)
      if(type=="max")
      {
        if(v_mid_left>v_mid_right)
        {
          right = mid_right
          v_right = v_mid_right
        }else
        {
          left = mid_left
          v_left = v_mid_left
        }
      }else
      {
        if(v_mid_left<v_mid_right)
        {
          right = mid_right
          v_right = v_mid_right
        }else
        {
          left = mid_left
          v_left = v_mid_left
        }
      }
    }
  }
}

compute_statistic<-function(b1,b2,tp,n,statistic_name)
{
  cm = list(TP=tp,
            FP = b1-tp,
            FN = b2-tp,
            TN = n-b1-b2+tp )
  statistic_cm(cm,statistic_name)
}

