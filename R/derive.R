#' @title
#' Derive Classification Metrics from Known Quantities using formulas
#'
#' @description
#' Derives a complete set of classification metrics, including true positive (tp),
#' false positive (fp), false negative (fn), true negative (tn), baserate (computer positive rate),
#' baserate2 (human positive rate), precision, recall, accuracy, kappa, false discovery rate (FDR),
#' false omission rate (FOR).
#' The function requires three \strong{independent} quantities—none of which can be derived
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

#' @name derive
#' @param inputs a list of three independent classification metrics
#' @return list of all classification metrics if input is valid, null otherwise.
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai
#' @examples
#' derive(list(baserate=0.1,precision=0.85,kappa=0.65))
#' @export
derive<-function(inputs)
{
  # change FDR to precision, baserate to b1 and baserate2 to b2
  if("FDR" %in% names(inputs) && "precision" %in% names(inputs))
  {
    stop(structure(list(message = "derive error: FDR and precision cannot used together.", code = "E000", value = inputs),
                   class = c("custom_error", "error", "condition")))
  }
  if("FDR" %in% names(inputs))
  {
    inputs["precision"] = 1-as.numeric(inputs["FDR"])
    inputs["FDR"]=NULL
  }
  if("baserate" %in% names(inputs))
  {
    inputs["b1"] = as.numeric(inputs["baserate"])
    inputs["baserate"]=NULL
  }
  if("baserate2" %in% names(inputs))
  {
    inputs["b2"] = as.numeric(inputs["baserate2"])
    inputs["baserate2"]=NULL
  }

  allowed_metrics = c("b1",
                      "b2",
                      "precision",
                      "recall",
                      "accuracy",
                      "FOR",
                      "kappa")
  if(!all(names(inputs) %in% allowed_metrics))
  {
    stop(structure(list(message = "Invalid input variable names.", code = "E001", value = inputs),
                   class = c("custom_error", "error", "condition")))
  }
  # make sure the input contains 3 unique names
  if(length(inputs)!=3 || length(unique(names(inputs)))!=3)
  {
    stop(structure(list(message = "The inputs are not three different metrics", code = "E002", value = inputs),
                   class = c("custom_error", "error", "condition")))
  }
  # make sure the pair doesn't contain kappa
  pair = inputs[1:2]
  target = inputs[3]
  if(names(pair[1])=="kappa")
  {
    pair = inputs[2:3]
    target = inputs[1]
  }
  if(names(pair[2])=="kappa")
  {
    pair = inputs[c(1,3)]
    target = inputs[2]
  }
  target_name = names(target)
  target_value = target[[1]]
  # validate input range
  try_range =  tryCatch({
  result <- metric_range(pair,target_name)  # Main computation
  list(value = result, error = NULL)  # Wrap successful result
},
error = function(e) {
  # Extract custom error attributes if present
  error_code <- if (!is.null(e$code)) e$code else "UNKNOWN"
  error_value <- if (!is.null(e$value)) e$value else NA
  list(value = NULL, error = list(message = e$message, code = error_code, value = error_value))
})
  target_range = try_range$value
  if(is.null(target_range))
  {
    stop(structure(list(message = "Metrics are not in right ranges", code = "E001", value = inputs),
                   class = c("custom_error", "error", "condition")))
  }
  if(target_value<target_range$min || target_value> target_range$max)
  {
    print(target_range)
    print(target_name)
    print(target_value)
    stop(structure(list(message = "Metrics are not in right ranges", code = "E002", value = inputs),
                   class = c("custom_error", "error", "condition")))
  }
  try_formula =  tryCatch({
    result <- formula_for_pair(pair) # Main computation
    list(value = result, error = NULL)  # Wrap successful result
  },
  error = function(e) {
    # Extract custom error attributes if present
    error_code <- if (!is.null(e$code)) e$code else "UNKNOWN"
    error_value <- if (!is.null(e$value)) e$value else NA
    list(value = NULL, error = list(message = e$message, code = error_code, value = error_value))
  })
  key_formula <- try_formula$value
  if(is.null(key_formula))
  {
    stop(structure(list(message = "Formula not found", code = "E001", value = pair),
                   class = c("custom_error", "error", "condition")))
  }
  # Find key range
  left = key_formula$lb_key
  right = key_formula$ub_key
  # x = seq(left,right,1e-5)
  # f<-function(x)
  # {
  #   as.numeric(derive_metric(key_formula, x,target_name))
  # }
  # result = lapply(x,f)
  # result = abs(unlist(result)-target_value)
  # idx = which(result==min(result))

  left_v = derive_metric(key_formula, left,target_name)
  right_v = derive_metric(key_formula, right,target_name)
  mid = (left+right)/2
  mid_v = derive_metric(key_formula,mid,target_name)
  fx<-function(x)
  {
    as.numeric(derive_metric(key_formula, x,target_name))
  }
  while((right-left)>1e-6)
  {
    x5 = seq(left,right,(right-left)/4)
    result = lapply(x5,fx)
    err = abs(unlist(result)-target_value)
    idx = which(err==min(err))[1]
    mid = x5[idx]
    mid_v = result[[idx]]
    if(idx==1)
    {
      right=x5[1]
    }else if(idx==5)
    {
      left=x5[4]
    }else
    {
      left = x5[idx-1]
      right = x5[idx+1]
    }

  }
 mid = (right+left)/2
#mid = x[idx[1]]
 cm = derive_key(key_formula,mid)
 m = metrics_from_cm(cm)
 m["baserate"]=m["b1"]
 m["baserate2"]=m["b2"]
 m["b1"]=NULL
 m["b2"]=NULL
 return(m)
}
formula_for_pair<-function(inputs)
{
  #df = range_formulas()
  # Validate inputs
  if (length(inputs) != 2 || !is.list(inputs)) {
    stop(structure(list(message = "Exactly 2 named inputs are required.", code = "E001", value = inputs),
                   class = c("custom_error", "error", "condition")))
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
  if(l1>=x[[1]]||x[[1]]>=u1||l2>=x[[2]]|x[[2]]>=u2)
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
  list(formulas=formulas,lb_key = l3, ub_key = u3,inputs=inputs)
}
derive_key<-function(key_formula,key_value)
{
  lb = key_formula$lb_key
  ub = key_formula$ub_key

  # find key value
  key_name = key_formula$var

  inputs = key_formula$inputs

  if(key_value<lb || key_value>ub)
  {
    stop(structure(list(message = "Invalid key value.", code = "E002", value = key_value),
                   class = c("custom_error", "error", "condition")))
  }
  input_names = names(inputs)
  x = inputs
  my_env = stats::setNames(c(x,key_value),c(input_names,key_formula$formulas$var3))
  tp = eval(parse(text = key_formula$formulas$tp), envir = my_env)
  fp = eval(parse(text = key_formula$formulas$fp), envir = my_env)
  fn = eval(parse(text = key_formula$formulas$fn), envir = my_env)
  if(tp<0 && abs(tp)<1e-10)
  {
    tp=1e-10
  }
  if(fp<0 && abs(fp)<1e-10)
  {
    fp=0
  }
  if(fn<0 && abs(fn)<1e-10)
  {
    fn=0
  }
  tn = 1 - tp - fp - fn
  if(tn<0 && abs(tn)<1e-10)
  {
    tn=1e-10
  }
  if(tp<0|tp>1|fp<0|fp>1|fn<0|fn>1|tn<0|tn>1)
  {
        stop(structure(list(message = "Invalid key formulas, please inform develop.", code = "E006", value = inputs),
                       class = c("custom_error", "error", "condition")))
  }
  s = tp+fp+fn+tn
  list(tp=tp/s,fp=fp/s,fn=fn/s,tn=tn/s)
}
derive_metric<-function(key_formula,key_value,target_metric_name)
{
  cm = derive_key(key_formula,key_value)
  m = metrics_from_cm(cm)
  return(m[target_metric_name])
}


