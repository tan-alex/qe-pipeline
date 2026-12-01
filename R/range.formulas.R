range_formulas<-function()
{
  cols<-c("var1","var2","var3","l1","u1","l2","u2","l3","u3","tp","fp","fn")
  df = data.frame(matrix(0,nrow=0,ncol=length(cols)))
  # 1 b1 b2
  df[nrow(df)+1,]=
    c("b1","b2","tp",
      "0","1","0","1",
      "0","min(b1,b2)",
      "tp","b1-tp","b2-tp")
  # 2 b1 precision
  df[nrow(df)+1,]=
    c("b1","precision","fn",
      "0","1","0","1",
      "0","1-b1",
      "b1*precision","b1-b1*precision","fn")
  # 3 b1 recall
  df[nrow(df)+1,]=
    c("b1","recall","tp",
      "0","1","0","1",
      "0","min(b1,recall)",
      "tp","b1-tp","fn=tp/recall-tp")
  # 4 b1 accuracy
  df[nrow(df)+1,]=
    c("b1","accuracy","tp",
      "0","1","0","1",
      "max(0,b1+accuracy-1)","b1",
      "tp","b1-tp","1-b1-accuracy+tp")
  # 5 b1 FOR
  df[nrow(df)+1,]=
    c("b1","FOR","tp",
      "0","1","0","1",
      "0","b1",
      "tp","b1-tp","FOR*(1-b1)")
  # 6 b1 kappa
  df[nrow(df)+1,]=
    c("b1","kappa","tp",
      "0","1","0","1",
      "max(0, b1*kappa/(2-2*b1-(1-2*b1)*kappa))","min(b1,(2*b1+(1-b1)*kappa)/(2-2*b1-(1-2*b1)*kappa))",
      "tp","b1-tp","(2*tp-b1*kappa)/((1-2*b1)*kappa+2*b1)-tp")
  # 7 b2 precision
  df[nrow(df)+1,]=
    c("b2","precision","tp",
      "0","1","0","1",
      "0","min(precision,b2)",
      "tp","tp/precision-tp","b2-tp")
  # 8 b2 recall
  df[nrow(df)+1,]=
    c("b2","recall","fp",
      "0","1","0","1",
      "0","1-b2",
      "b2*recall","fp","b2-b2*recall")
  # 9 b2 accuracy
  df[nrow(df)+1,]=
    c("b2","accuracy","tp",
      "0","1","0","1",
      "max(0,accuracy+b2-1)","min(b2,accuracy)",
      "tp","1-accuracy-b2+tp","b2-tp")
  # 10 b2 FOR
  df[nrow(df)+1,]=
    c("b2","FOR","tp",
      "0","1","0","1",
      "(b2-FOR)/(1-FOR)","b2",
      "tp","1-(b2-tp)/FOR-tp","b2-tp")
  # 11 b2 kappa
  df[nrow(df)+1,]=
    c("b2","kappa","tp",
      "0","1","0","1",
      "max(0, b2*kappa/(2-2*b2-(1-2*b2)*kappa))","min(b2,(2*b2+(1-b2)*kappa)/(2-2*b2-(1-2*b2)*kappa))",
      "tp","(2*tp-b2*kappa)/((1-2*b2)*kappa+2*b2)-tp","b2-tp")
  # 12 precision recall
  df[nrow(df)+1,]=
    c("precision","recall","tp",
      "0","1","0","1",
      "0","min(1,precision,recall,recall*precision/(precision+recall-recall*precision))",
      "tp","tp/precision-tp","tp/recall-tp")
    # tp+tp/precision-tp + tp/recall-tp<=1
    # tp/precision+tp/recall-tp<=1
    # tp*recall + tp*precision - tp*precision*recall<=precision*recall
    # tp<=precision*recall/(recall+precision-precision*recall)
  # 13 precision accuracy
  df[nrow(df)+1,]=
    c("precision","accuracy","tp",
      "0","1","0","1",
      "0","min(1,accuracy,(1-accuracy)*precision/(1-precision))",
      "tp","tp/precision-tp","1-tp/precision-accuracy+tp")
  # 14 precision FOR
  df[nrow(df)+1,]=
    c("precision","FOR","tp",
      "0","1","0","1",
      "0","precision",
      "tp","tp/precision-tp","FOR*(1-tp/precision)")
  # 15 precision kappa
  df[nrow(df)+1,]=
    c("precision","kappa","tp",
      "0","1",
      "0","1",
      "0","min(precision,(2*precision-(1+precision)*kappa)/2/(1-kappa))",
      "tp","tp/precision-tp","tp*((2*precision-kappa)/(precision*kappa+2*tp*(1-kappa))-1)")

  # 16 recall accuracy
  df[nrow(df)+1,]=
    c("recall","accuracy","tp",
      "0","1","0","1",
      "0","min(1,accuracy,(1-accuracy)*recall/(1-recall))",
      "tp","1-(1-recall)/recall*tp-accuracy","(1-recall)/recall*tp")
  # 17 recall FOR
  df[nrow(df)+1,]=
    c("recall","FOR","tp",
      "0","1","0","1",
      "0","min(recall, (recall*FOR)/(1-recall+recall*FOR))",
      "tp","1-(1-recall+recall*FOR)/(recall*FOR)*tp","(1-recall)/recall*tp")
  # 18 recall kappa
  df[nrow(df)+1,]=
    c("recall","kappa","tp",
      "0","1","0","1",
      "0","recall-(1-recall)/(2*(1-kappa))*kappa ",
      "tp","(2*(recall-tp)*(1-kappa)-(1-recall)*kappa)*tp/(2*tp*(1-kappa)+kappa*recall)",
      "(1-recall)/recall*tp")
  # 19 accuracy FOR
  df[nrow(df)+1,]=
    c("accuracy","FOR","tp",
      "0","1","0","1",
      "max(0, (accuracy+FOR-1)/FOR)","accuracy",
      "tp","1-accuracy-(accuracy-tp)*FOR/(1-FOR) ","(accuracy-tp)*FOR/(1-FOR)")
  # 20-A accuracy kappa
  df[nrow(df)+1,]=
    c("accuracy","kappa","tp",
      "0","1","0","1",
      "(accuracy-sqrt(accuracy^2-2*(1-accuracy)*kappa/(1-kappa)))/2",
      "(accuracy+sqrt(accuracy^2-2*(1-accuracy)*kappa/(1-kappa)))/2",
      "tp",
      "((1-accuracy)+sqrt((1-accuracy)^2-2/(1-kappa)*(-2*(tp-accuracy)*tp*(1-kappa)-(1-accuracy)*kappa)))/2",
      "((1-accuracy)-sqrt((1-accuracy)^2-2/(1-kappa)*(-2*(tp-accuracy)*tp*(1-kappa)-(1-accuracy)*kappa)))/2")
  # 20-B accuracy kappa, swap fp and fn
  df[nrow(df)+1,]=
    c("accuracy","kappa","tp",
      "0","1","0","1",
      "(accuracy-sqrt(accuracy^2-2*(1-accuracy)*kappa/(1-kappa)))/2",
      "(accuracy+sqrt(accuracy^2-2*(1-accuracy)*kappa/(1-kappa)))/2",
      "tp",
      "((1-accuracy)-sqrt((1-accuracy)^2-2/(1-kappa)*(-2*(tp-accuracy)*tp*(1-kappa)-(1-accuracy)*kappa)))/2",
      "((1-accuracy)+sqrt((1-accuracy)^2-2/(1-kappa)*(-2*(tp-accuracy)*tp*(1-kappa)-(1-accuracy)*kappa)))/2"
      )

  # 21 FOR kappa
  df[nrow(df)+1,]=
    c("FOR","kappa","tp",
      "0","1",
      "0",
      "min(1,2*(1-FOR)/(2-FOR))",
      "(kappa*FOR)/(2*(1-kappa)*(1-FOR))",
      "1",
      "tp",
      "1/(4*(1-kappa)*FOR)*((2*(1-kappa)*((tp*(1-FOR)+FOR*(1-tp)))+(1-FOR)*kappa)-sqrt((2*(1-kappa)*((tp*(1-FOR)+FOR*(1-tp)))+(1-FOR)*kappa)^2-8*(1-kappa)*FOR*(2*(1-kappa)*tp*(1-(tp*(1-FOR)+FOR))-(1-tp)*FOR*kappa)))
",
      "(1-tp)*FOR-FOR/(4*(1-kappa)*FOR)*((2*(1-kappa)*((tp*(1-FOR)+FOR*(1-tp)))+(1-FOR)*kappa)-sqrt((2*(1-kappa)*((tp*(1-FOR)+FOR*(1-tp)))+(1-FOR)*kappa)^2-8*(1-kappa)*FOR*(2*(1-kappa)*tp*(1-(tp*(1-FOR)+FOR))-(1-tp)*FOR*kappa)))")

  colnames(df)<-cols

  df
}
# usethis::use_data(df,overwrite = TRUE)
