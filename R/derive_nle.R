#' @title
#' Derive Classification Metrics from Known Quantities using nle
#'
#' @description
#' Derives a complete set of classification metrics, including true positive (tp),
#' false positive (fp), false negative (fn), true negative (tn), baserate (computer positive rate),
#' baserate2 (human positive rate), precision, recall, accuracy, kappa, false discovery rate (FDR),
#' false omission rate (FOR), F1 score, Matthews Correlation Coefficient (MCC), specificity,
#' False Positive Rate (FPR), False Negative Rate (FNR), and Youden's Index.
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
#'   # F1 score (harmonic mean of precision and recall)
#'  \deqn{F1 = 2 * (precision * recall) / (precision + recall)}
#'  # Matthews Correlation Coefficient (MCC)
#'  \deqn{MCC = \frac{tp \cdot tn - fp \cdot fn}{\sqrt{(tp + fp)(tp + fn)(tn + fp)(tn + fn)}}}
#'  # Specificity (true negative rate)
#'  \deqn{specificity = tn / (tn + fp)}
#'  # False Positive Rate (FPR)
#'  \deqn{FPR = fp / (fp + tn)}
#'  # False Negative Rate (FNR)
#'  \deqn{FNR = fn / (fn + tp)}
#'  # Youden's Index (balance between sensitivity and specificity)
#'  \deqn{youden\_index = recall + specificity - 1}
#'
#' The above system of equations is solvable if and only if valid values of three
#' independent metrics are given as input values. Three metrics are independent if none of them can
#' be derived from the other two. For example, \eqn{tp, fp, precision} are not independent,
#' because \eqn{precision} can be derived from \eqn{tp, fp}. The input values may be invalid, making
#' it impossible to solve the equations.
#'
#' In addition to solving the equations, the output needs to be valid, i.e., all metrics should be within
#' the expected range. The metrics can be grouped into two categories based on their ranges:
#'
#' \strong{Metrics in the range [0, 1]}:
#' \itemize{
#'   \item True Positive (tp)
#'   \item False Positive (fp)
#'   \item False Negative (fn)
#'   \item True Negative (tn)
#'   \item Precision
#'   \item Recall
#'   \item Accuracy
#'   \item F1 score
#'   \item Specificity
#'   \item FPR (False Positive Rate)
#'   \item FNR (False Negative Rate)
#'   \item FDR (False Discovery Rate)
#'   \item FOR (False Omission Rate)
#' }
#'
#' \strong{Metrics in the range [-1, 1]}:
#' \itemize{
#'   \item MCC (Matthews Correlation Coefficient)
#'   \item Kappa
#'   \item Youden Index
#' }

#'
#' @name derive_nle
#' @export
#' @param x a list of three independent classification metrics
#' @return list of all classification metrics if input is valid, null otherwise.
#' @references
#' Shaffer, D. W., & Cai, Z. (2024, November).
#' Perfect Sampling.
#' In International Conference on Quantitative Ethnography (pp. 40-57).
#' Cham: Springer Nature Switzerland.
#' @author
#' Zhiqiang Cai
#' @examples
#' derive_nle(list(tp=0.1,fp=0.01,kappa=0.5))
####' ###export # don't export this function
### usethis::use_package("nleqslv")

derive_nle <- function(x) {
  if (is.null(x)) {
    return(NULL)
  }

  # Known values (NA for unknown variables)
  known_values <- list(tp = NA, fp = NA, fn = NA, tn = NA,
                       baserate = NA, baserate2 = NA,
                       precision = NA, recall = NA, accuracy = NA,
                       pc = NA,
                       kappa = NA, falsediscovery = NA, falseomission = NA,
                       f1_score = NA,
                       #mcc = NA,
                       specificity = NA,
                       fpr = NA, fnr = NA, youden_index = NA
                       )

  # Input validity
  valid_input = TRUE
  valid_names = names(known_values)
  x_names = names(x)
  invalid_names = setdiff(x_names, valid_names)
  code=1
  # Define the maximally 3-dependent sets
  file_path <- system.file("extdata", "invalid_triplets.csv", package = "QEPipeline")
  invalid_triplets <- utils::read.csv(file_path,stringsAsFactors = FALSE)
  is_invalid_triplet <- function(invalid_triplets, triplet) {
    # Sort each row of the data frame and the triplet
    sorted_rows <- t(apply(invalid_triplets, 1, sort))
    sorted_triplet <- sort(triplet)

    # Check if any row matches the sorted triplet
    any(apply(sorted_rows, 1, function(row) all(row == sorted_triplet)))
  }


  tryCatch({
    if (length(invalid_names) > 0) {
      code<<-0
      stop()
      #stop(paste0("Unrecognized metrics: ", paste(invalid_names, collapse = ", ")))
    }
    if (length(x_names) != 3)
    {
      code<<-3
      stop()
      #stop("Number of metrics is not 3. Please use 3 independent valid metrics.")
    }
    if (is_invalid_triplet(invalid_triplets,x_names)) {
      code <<-4
      stop()
      #stop("Input metrics are not independent or not valid. Please use 3 independent valid metrics.")
    }
  },
  error = function(e) {
    # message("Error occurred: ", e$message)
    valid_input <<- FALSE
  })

  solution = NULL
  if (valid_input) {
    # Assign known values
    known_values[names(x)] = x

    # General start values
    start_values <- list(tp = 0.3, fp = 0.1, fn = 0.1, tn = 0.5,
                         baserate = 0.4, baserate2 = 0.4,
                         precision = 0.6, recall = 0.6, accuracy = 0.8,
                         kappa = 0.5, pc = 0.1, # pc is only use to compute kappa
                         falsediscovery = 0.1, falseomission = 0.1 ,
                         f1_score = 0.6,
                         #mcc = 0.5,
                         specificity = 0.6,
                         fpr = 0.4, fnr = 0.4, youden_index = 0.2
                         )

    start_values[names(x)] = x

    # Define a wrapper to convert between vector and named list
    vector_to_list <- function(vec, names) stats::setNames(as.list(vec), names)
    list_to_vector <- function(lst) unlist(lst)

    # Define the system of equations with named variables and known_values passed as an argument
    equations <- function(vars, known_values) {
      with(vars, {
        eqs <- c(
          # Original equations
          tp + fp + fn + tn - 1,                  # 1. Confusion matrix constraints
          baserate - tp - fp,                      # 2. Classified positive rate
          baserate2 - tp - fn,                     # 3. True positive rate
          precision * baserate - tp,               # 4. Precision
          recall * baserate2 - tp,                 # 5. Recall
          accuracy - tp - tn,                      # 6. Accuracy
          pc - baserate * baserate2 - (1 - baserate) * (1 - baserate2),  # 7. Chance agreement probability
          kappa*(1-pc) - (accuracy  - pc),       # 8. Kappa
          falsediscovery*baserate  - fp,         # 9. False discovery rate
          falseomission*(1 - baserate)   - fn,    # 10. False omission rate

          # New equations for added metrics
          f1_score * (precision + recall) - 2 * (precision * recall) ,    # 11. F1 Score
          #mcc *  sqrt((tp + fp) * (tp + fn) * (tn + fp) * (tn + fn)) - ((tp * tn - fp * fn)),  # 12. Matthews Correlation Coefficient
          specificity * (tn + fp) - tn ,                                # 13. Specificity
          fpr * (tn + fp) - fp,                                        # 14. False positive rate
          fnr * (tp + fn) - fn ,                                        # 15. False negative rate
          youden_index - (recall + specificity - 1),                     # 16. Youden Index

          # Add equations for known variables with constraints (for all metrics)
          if (!is.na(known_values$tp)) tp - known_values$tp,
          if (!is.na(known_values$fp)) fp - known_values$fp,
          if (!is.na(known_values$fn)) fn - known_values$fn,
          if (!is.na(known_values$tn)) tn - known_values$tn,
          if (!is.na(known_values$baserate)) baserate - known_values$baserate,
          if (!is.na(known_values$baserate2)) baserate2 - known_values$baserate2,
          if (!is.na(known_values$precision)) precision - known_values$precision,
          if (!is.na(known_values$recall)) recall - known_values$recall,
          if (!is.na(known_values$accuracy)) accuracy - known_values$accuracy,
          if (!is.na(known_values$kappa)) kappa - known_values$kappa,
          if (!is.na(known_values$falsediscovery)) falsediscovery - known_values$falsediscovery,
          if (!is.na(known_values$falseomission)) falseomission - known_values$falseomission,
          if (!is.na(known_values$f1_score)) f1_score - known_values$f1_score ,
          #if (!is.na(known_values$mcc)) mcc - known_values$mcc,
          if (!is.na(known_values$specificity)) specificity - known_values$specificity,
          if (!is.na(known_values$fpr)) fpr - known_values$fpr,
          if (!is.na(known_values$fnr)) fnr - known_values$fnr,
          if (!is.na(known_values$youden_index)) youden_index - known_values$youden_index,
          if (!is.na(known_values$pc)) pc - known_values$pc
        )
        eqs
      })
    }

    # Define a function for nleqslv that passes known_values
    adjusted_equations <- function(vec, known_values) {
      vars <- vector_to_list(vec, names(start_values))
      equations(vars, known_values)  # Pass known_values explicitly
    }

    # Solve the system
    tryCatch({
      result <- nleqslv::nleqslv(
        x = list_to_vector(start_values),
        fn = function(vec) adjusted_equations(vec, known_values)
      )
      if (result$termcd != 1) {
        code<<-5
        stop()
        #stop(paste0("nleqslv error: ", result$message, ", termination code: ", result$termcd))
      }
      # Convert solution back to named list
      rx = result$x
      rx[which(abs(rx) < 1e-10)] = 0
      solution <- vector_to_list(rx, names(start_values))

      neg = -1e-10
      if (solution$tp < neg | solution$fp < neg | solution$fn < neg | solution$tn < neg) {
        code<<-6
        stop()
        #stop("output error: no valid output found for given input.")
      }

    },
    error = function(e) {
      # Handle error: show message and return NULL
      # message("An error occurred during solving: ", e$message)
      solution <<- NULL
    })
  }

  return(list(solution=solution,code=code))
}
