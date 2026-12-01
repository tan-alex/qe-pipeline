# cm_generation:
# generate a random confusion matrix
# used to test functions
cm_generation<-function()
{
  # assumption
  # b1, b2<1/2

  b1 = stats::runif(1,min=0.0000001,max=0.499999)
  b2 = stats::runif(1,min=0.0000001,max=0.499999)
  pc = b1*b2+(1-b1)*(1-b2)

  # b1=tp+fp
  # b2 = tp + fn
  # accuracy = 1-fp-fn
  # fp + fn = 1-accuracy
  # b1+b2 = 2*tp + fp+fn
  # b1+b2 = 2*tp+1-accuracy
  #  tp = (b1+b2+accuracy-1)/2
  # it is required that tp>=0,fp>=0 and fn>=0
  # b1-tp>=0
  # b1 - b1/2 - b2/2-accuracy/2+1/2>=0
  # accuracy/2<=b1/2-b2/2+1/2
  # accuracy <= 1-abs(b1-b2)
  accuracy = stats::runif(1,min=pc,max=(1-abs(b1-b2)))
    tp = (b1+b2+accuracy-1)/2
    fp = b1-tp
    fn = b2-tp
    tn = 1-tp-fp-fn
  return(list(tp = tp,fp=fp,fn=fn,tn=tn))
}
# compute all metrics of interest from confusion matrix
metrics_from_cm<-function(x)
{
  # consider a 2 by 2 confusion matrix x
  # with column 1 as tp and fp,
  # column 2 as fn and tn.
  # the values of x could be raw count or proportions
  # compute all metrics of interest

  if(abs(sum(unlist(x))-1)>1e-8)
  {
    return(NA)
  }
  tp = x$tp
  fp = x$fp
  fn = x$fn
  tn = x$tn
  b1 = tp + fp
  b2 = tp + fn
  baserate = b1
  baserate2 = b2
  precision = ifelse(b1>0, tp/b1,NA)
  recall = ifelse(b2>0,tp/b2,NA)
  accuracy = tp+tn

  pc = b1*b2+(1-b1)*(1-b2)
  kappa = ifelse(pc<1,(accuracy-pc)/(1-pc),NA)
  falsediscovery = ifelse(baserate>0, fp/baserate, NA)
  falseomission  = ifelse(baserate<1, fn/(1 - baserate),NA)    # 10. False omission rate

  # New equations for added metrics
  #f1_score = ifelse (precision + recall>0, 2 * (precision * recall)/(precision+recall),NA)
  #mcc = ifelse(  sqrt((tp + fp) * (tp + fn) * (tn + fp) * (tn + fn))>0,
  #               (tp * tn - fp * fn)/sqrt((tp + fp) * (tp + fn) * (tn + fp) * (tn + fn)), NA)  # Matthews Correlation Coefficient
  #specificity = ifelse(tn + fp > 0, tn/(tn + fp ), NA)                             # 13. Specificity
  #fpr = ifelse(tn + fp > 0,  fp/(tn + fp), NA)                                    # 14. False positive rate
  #fnr = ifelse(tp + fn > 0,  fn/(tp + fn) ,  NA)                                      # 15. False negative rate
  #youden_index = (recall + specificity - 1)
  return(list(
              tp = tp,
              fp = fp,
              fn = fn,
              tn = tn,
              b1 = b1,
              b2 = b2,
              precision = precision,
              recall = recall,
              accuracy = accuracy,
              kappa = kappa,
              #pc = pc,
              FDR = falsediscovery,
              FOR = falseomission
#              f1_score = f1_score,
#              mcc = mcc,
#              specificity = specificity,
#              fpr = fpr,
#              fnr = fnr,
#              youden_index = youden_index
  ))
}

