#' @title
#' Derive the Range of a  Classification Metric from Known Quantities
#'
#' @description
#' Derives the range of a classification metric from a pair of given metrics.
#' The pair is formed by two of the following metrics, including  baserate (computer positive rate),
#' baserate2 (human positive rate), precision, recall, accuracy, kappa, false discovery rate (FDR),
#' false omission rate (FOR).
#' The metrics in the pair and the one that is specified to compute range
#' needs to be three \strong{independent} quantities—none of which can be derived
#' from the other two—as inputs, and it derives the remaining metrics based on their
#' mathematical relationships.
#'
#' @details
#' The mathematical relationships of all metrics in our consideration are set by the following set of equations:
#'
#' # Total sum of all elements in confusion matrix
#'  \deqn{tp + fp + fn + tn = 1}
#'  # Base rate (classified positive rate)
#'  \deqn{baserate = tp + fp}
#'  # Base rate 2 (actual positive rate)
#'  \deqn{baserate2 = tp + fn}
#'  # Precision (positive predictive value)
#'  \deqn{precision = tp / baserate}
#'  # Recall (sensitivity, true positive rate)
#'  \deqn{recall = tp / baserate2}
#'  # Accuracy (correct classifications)
#'  \deqn{accuracy = tp + tn}
#'  # Probability of chance agreement
#'  \deqn{pc = baserate * baserate2 + (1-baserate)(1-baserate2) }
#'  # Kappa (agreement between observed and expected accuracy)
#'  \deqn{kappa = (a-pc) / (1-pc)}
#'  # False Discovery Rate (FDR)
#'  \deqn{FDR = fp / baserate}
#'  # False Omission Rate (FOR)
#'  \deqn{FOR = fn / (1-baserate)}

#' The above system of equations is solvable if and only if valid values of three
#' independent metrics are given as input values. Three metrics are independent if none of them can
#' be derived from the other two. For example, \eqn{tp, fp, precision} are not independent,
#' because \eqn{precision} can be derived from \eqn{tp, fp}. The input values may be invalid, making
#' it impossible to solve the equations.
#'
#' Even when the three metrics are independent, the solution to the system may not be unique.
#' For example, given tp, accuracy and kappa, there are two possible values for most of the other metrics.
#'
#' In addition to existence and uniqueness of the equations,
#' the output needs to be valid, i.e., all metrics should be within
#' the expected range, namely, [-1,1] for Cohen's kappa and [0,1] for others.
#'
#' In this function, as input, we further assume that the baserate and baserate2 are in the range of (0,1/2);
#' and kappa in the range of (0,1).
#'
#' The range function takes a pair of metrics and determines the range of another metic.

#' @name metric_range
#' @param inputs a list of two classification metrics
#' @param v a metric name for which the range will be computed
#' @return min and max of the range of v
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai
#' @examples
#' metric_range(list(baserate=0.1,precision=0.85),"kappa")
#' @export
metric_range<-function(inputs,v)
{
  # load formulas
  #df = range_formulas()
  #data(df)
  # Validate inputs
  if (length(inputs) != 2 || !is.list(inputs)) {
    stop(structure(list(message = "Exactly 2 named inputs are required.", code = "E001", value = inputs),
                   class = c("custom_error", "error", "condition")))
  }
  # change FDR to precision, baserate to b1 and baserate2 to b2
  if("FDR" %in% names(inputs))
  {
    inputs["precision"] = 1-inputs["FDR"]
    inputs["FDR"]=NULL
  }
  if("baserate" %in% names(inputs))
  {
    inputs["b1"] = inputs["baserate"]
    inputs["baserate"]=NULL
  }
  if("baserate2" %in% names(inputs))
  {
    inputs["b2"] = inputs["baserate2"]
    inputs["baserate2"]=NULL
  }
  # change FDR to precision, baserate to b1 and baserate2 to b2
  if(v=="FDR"  )
  {
    v="precision"
  }
  if(v=="baserate")
  {
    v="b1"
  }
  if(v=="baserate2")
  {
    v="b2"
  }
  # Identify the input combination
  input_names = names(inputs)
  formulas <- df[
    (df$var1 == input_names[1] & df$var2 == input_names[2]) |
      (df$var1 == input_names[2] & df$var2 == input_names[1]),]

  # Check if the match is unique,
  # Note: for the pair accuracy:kappa, the match is not unique, which
  #       is excluded here
  if (nrow(formulas) !=1) {
    stop(structure(list(message = "The formulas for the input combination is not found", code = "E002", value = inputs),
                   class = c("custom_error", "error", "condition")))
  }

  # Get range of var1 in valid range
  l1 = eval(parse(text = formulas$l1), envir = inputs)
  u1 = eval(parse(text = formulas$u1), envir = inputs)
  # Get range of var2, could be function of inputs
  l2 = eval(parse(text = formulas$l2), envir = inputs)
  u2 = eval(parse(text = formulas$u2), envir = inputs)
  # Check if range of var2 is valid
  if(l2>u2)
  {
    stop(structure(list(message = "The second input variable doesn't have a valid range.", code = "E003", value = inputs),
                   class = c("custom_error", "error", "condition")))
  }
  x=inputs
  if(l1>=x[1]|x[1]>=u1|l2>=x[2]|x[2]>=u2)
  {
    stop(structure(list(message = "The input values are not in the valid range", code = "E004", value = inputs),
                   class = c("custom_error", "error", "condition")))
  }
  # Find key range
  l3 = eval(parse(text = formulas$l3), envir = inputs)+1e-10
  u3 = eval(parse(text = formulas$u3), envir = inputs)-1e-10
  if(l3>=u3)
  {
    stop(structure(list(message = "Invalid key range, please inform develop.", code = "E005", value = inputs),
                   class = c("custom_error", "error", "condition")))
  }
  # find max for the key variable
  max_v = -1
  max_position = 0
  left = l3
  right = u3
  monotonic = 0
  while(right-left>1e-6)
  {
    for(i in 0:4)
    {
      step = (right-left)/4
      key = l3+i*step
      my_env = stats::setNames(c(x,key),c(input_names,formulas$var3))
      tp = eval(parse(text = formulas$tp), envir = my_env)
      if(abs(tp)<1e-10)
      {
        tp=1e-10
      }
      fp = eval(parse(text = formulas$fp), envir = my_env)
      if(abs(fp)<1e-10)
      {
        fp=0
      }
      fn = eval(parse(text = formulas$fn), envir = my_env)
      if(abs(fn)<1e-10)
      {
        fn=0
      }

      tn = 1 - tp - fp - fn
      if(abs(tn)<1e-10)
      {
        tn=1e-10
      }
      #cat("\ntp=",tp,", fp=",fp,", fn=",fn,", tn=",tn)
      if(tp<0|tp>1|fp<0|fp>1|fn<0|fn>1|tn<0|tn>1)
      {
        stop(structure(list(message = "Invalid key formulas, please inform develop.", code = "E006", value = inputs),
                       class = c("custom_error", "error", "condition")))
      }
      s = tp+fp+fn+tn
      m = metrics_from_cm(list(tp=tp/s,fp=fp/s,fn=fn/s,tn=tn/s))
      if(!v%in%names(m))
      {
        stop(structure(list(message = "Invalid target variable name.", code = "E007", value = inputs),
                       class = c("custom_error", "error", "condition")))
      }
      tv = unlist(m[v],use.names = FALSE)
      if(tv>max_v)
      {
        max_v = tv
        max_position = i
      }
    }
    if(max_position==0|max_position==4)
    {
      monotonic=1
      break
    }
    left = left+(max_position-1)*step
    right = left+2*step
  }
  # find min
  min_v = 1
  min_position = 0
  left = l3
  right = u3
  while(right-left>1e-6)
  {
    step = (right-left)/4
    for(i in 0:4)
    {
      key = l3+i*step
      my_env = stats::setNames(c(x,key),c(input_names,formulas$var3))
      tp = eval(parse(text = formulas$tp), envir = my_env)
      if(abs(tp)<1e-10)
      {
        tp=1e-10
      }
      fp = eval(parse(text = formulas$fp), envir = my_env)
      if(abs(fp)<1e-10)
      {
        fp=0
      }
      fn = eval(parse(text = formulas$fn), envir = my_env)
      if(abs(fn)<1e-10)
      {
        fn=0
      }
      tn = 1 - tp - fp - fn
      if(abs(tn)<1e-10)
      {
        tn=1e-10
      }
      if(tp<0|tp>1|fp<0|fp>1|fn<0|fn>1|tn<0|tn>1)
      {
        stop(structure(list(message = "Invalid key formulas, please inform develop.", code = "E008", value = inputs),
                       class = c("custom_error", "error", "condition")))
      }
      s = tp+fp+fn+tn
      m = metrics_from_cm(list(tp=tp/s,fp=fp/s,fn=fn/s,tn=tn/s))
      if(!v%in%names(m))
      {
        stop(structure(list(message = "Invalid target variable name.", code = "E009", value = inputs),
                       class = c("custom_error", "error", "condition")))
      }
      tv = unlist(m[v],use.names = FALSE)
      if(tv<min_v)
      {
        min_v = tv
        min_position = i
      }
    }
    if(min_position==0|min_position==4)
    {
      monotonic=1
      break
    }
    left = left+(min_position-1)*step
    right = left+2*step
  }

  #list(min=min_v,max=max_v,monotonic = monotonic)
  list(min=min_v,max=max_v)
}

