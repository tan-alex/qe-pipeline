# Function to update ratings and modified data
update_ratings <- function(df, code, rater_name,row_number, new_rating) {
  df[df$row_number == row_number, paste0(code, "_",rater_name)] <- new_rating
  df
}

# Function to calculate metrics
calculate_metrics <- function(df, code_column, rater_name,group_column, subgroup_value) {
  # Calculate tp, fp, fn, tn for all
  tp_all <- sum(df[[code_column]] == 1 & df[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
  fp_all <- sum(df[[code_column]] == 0 & df[[paste0(code_column, "_",rater_name)]] == 1, na.rm = TRUE)
  fn_all <- sum(df[[code_column]] == 1 & df[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)
  tn_all <- sum(df[[code_column]] == 0 & df[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

  baserate_all <- mean(df[[code_column]], na.rm = TRUE)
  df_all <- qestats::metrics_range(tp = tp_all, fp = fp_all, fn = fn_all, tn = tn_all, N = nrow(df), baserate = baserate_all, alpha = 0.05)
  df_all$group <- "All"

  if (!is.null(group_column) && group_column != "" && !is.null(subgroup_value) && subgroup_value != "") {
    subgroup_data <- df[df[[group_column]] == subgroup_value, ]
    other_data <- df[df[[group_column]] != subgroup_value, ]

    # Calculate tp, fp, fn, tn for subgroup
    tp_subgroup <- sum(subgroup_data[[code_column]] == 1 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fp_subgroup <- sum(subgroup_data[[code_column]] == 0 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fn_subgroup <- sum(subgroup_data[[code_column]] == 1 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)
    tn_subgroup <- sum(subgroup_data[[code_column]] == 0 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

    baserate_subgroup <- mean(subgroup_data[[code_column]], na.rm = TRUE)
    df_subgroup <- qestats::metrics_range(tp = tp_subgroup, fp = fp_subgroup, fn = fn_subgroup, tn = tn_subgroup, N = nrow(subgroup_data), baserate = baserate_subgroup, alpha = 0.05)
    df_subgroup$group <- subgroup_value

    # Calculate tp, fp, fn, tn for other
    tp_other <- sum(other_data[[code_column]] == 1 & other_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fp_other <- sum(other_data[[code_column]] == 0 & other_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fn_other <- sum(other_data[[code_column]] == 1 & other_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)
    tn_other <- sum(other_data[[code_column]] == 0 & other_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

    baserate_other <- mean(other_data[[code_column]], na.rm = TRUE)
    df_other <- qestats::metrics_range(tp = tp_other, fp = fp_other, fn = fn_other, tn = tn_other, N = nrow(other_data), baserate = baserate_other, alpha = 0.05)
    #df_other$group <- paste("Other than", subgroup_value)
    df_other$group <- paste("Other" )
    df <- rbind(df_all, df_subgroup, df_other)
  } else {
    df <- df_all
  }

  df=df[,c("group","metric","lower","mean","upper")]
  colnames(df)<-c("group","metric","lower","sample_value","upper")
  df
}

# Function to calculate contingency tables
calculate_contingency_tables <- function(df, code_column,rater_name, group_column, subgroup_value) {
  # Calculate tp, fp, fn, tn for all
  tp_all <- sum(df[[code_column]] == 1 & df[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
  fp_all <- sum(df[[code_column]] == 0 & df[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
  fn_all <- sum(df[[code_column]] == 1 & df[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)
  tn_all <- sum(df[[code_column]] == 0 & df[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

  contingency_table_all <- data.frame(
    group = c("All:Yes", "All:No"),
    "Actual Yes" = c(tp_all, fn_all),
    "Actual No" = c(fp_all, tn_all)
  )

  if (!is.null(group_column) && group_column != "" && !is.null(subgroup_value) && subgroup_value != "") {
    subgroup_data <- df[df[[group_column]] == subgroup_value, ]
    other_data <- df[df[[group_column]] != subgroup_value, ]

    # Calculate tp, fp, fn, tn for subgroup
    tp_subgroup <- sum(subgroup_data[[code_column]] == 1 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fp_subgroup <- sum(subgroup_data[[code_column]] == 0 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fn_subgroup <- sum(subgroup_data[[code_column]] == 1 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)
    tn_subgroup <- sum(subgroup_data[[code_column]] == 0 & subgroup_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

    contingency_table_subgroup <- data.frame(
      group = c(paste(subgroup_value, ":Yes"), paste(subgroup_value, ":No")),
      "Actual Yes" = c(tp_subgroup, fn_subgroup),
      "Actual No" = c(fp_subgroup, tn_subgroup)
    )

    # Calculate tp, fp, fn, tn for other
    tp_other <- sum(other_data[[code_column]] == 1 & other_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fp_other <- sum(other_data[[code_column]] == 0 & other_data[[paste0(code_column,"_", rater_name)]] == 1, na.rm = TRUE)
    fn_other <- sum(other_data[[code_column]] == 1 & other_data[[paste0(code_column, "_",rater_name)]] == 0, na.rm = TRUE)
    tn_other <- sum(other_data[[code_column]] == 0 & other_data[[paste0(code_column,"_", rater_name)]] == 0, na.rm = TRUE)

    contingency_table_other <- data.frame(
      group = c("Other:Yes", "Other:No"),
      "Actual Yes" = c(tp_other, fn_other),
      "Actual No" = c(fp_other, tn_other)
    )

    df <- rbind(contingency_table_all, contingency_table_subgroup, contingency_table_other)
  } else {
    df <- contingency_table_all
  }

  df
}
