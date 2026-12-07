# yardstick metrics for abundance and population size estimates.

log_ratios <- function(truth, estimate, case_weights, na_rm) {
  yardstick::check_numeric_metric(truth, estimate, case_weights)
  if (!is.null(case_weights)) {
    cli::cli_abort("This metric does not support case weights.", call = NULL)
  }
  if (na_rm) {
    res <- yardstick::yardstick_remove_missing(truth, estimate, case_weights)
    truth <- res$truth
    estimate <- res$estimate
  } else if (yardstick::yardstick_any_missing(truth, estimate, case_weights)) {
    return(NULL)
  }
  if (any(truth <= 0) || any(estimate <= 0)) {
    cli::cli_abort("{.arg truth} and {.arg estimate} must be positive for log ratios.",
                   call = NULL)
  }
  log(estimate / truth)
}

#' Median symmetric accuracy
#'
#' `median_sym_accuracy()` is the median symmetric accuracy of Morley et
#' al. (2018),
#' \deqn{\zeta = 100\,(e^{\mathrm{median}\,|\log(\hat y / y)|} - 1)}
#' a percentage error on the log scale that treats over- and
#' under-estimates by the same factor equally and is robust to outliers.
#' It suits abundance and population size forecasts, which are positive
#' and span orders of magnitude.
#'
#' @param data A data frame with the `truth` and `estimate` columns.
#' @param truth,estimate <[`tidy-select`][dplyr::dplyr_tidy_select]>
#'   Observed and predicted positive values (vectors for `_vec()`).
#' @param na_rm Remove missing values before computing?
#' @param case_weights Not supported; must be `NULL`.
#' @param ... Not used.
#'
#' @return For the data frame method, a tibble with columns `.metric`,
#'   `.estimator` and `.estimate`. For `median_sym_accuracy_vec()`, a
#'   single number.
#' @references Morley, S. K., Brito, T. V. and Welling, D. T. (2018).
#'   Measures of model performance based on the log accuracy ratio. *Space
#'   Weather*, 16, 69-88. \doi{10.1002/2017SW001669}
#' @family tidypopr metrics
#' @export
#' @examples
#' counts <- tibble::tibble(observed = c(10, 50, 200, 800),
#'                          predicted = c(12, 40, 260, 700))
#' median_sym_accuracy(counts, observed, predicted)
median_sym_accuracy <- function(data, ...) {
  UseMethod("median_sym_accuracy")
}
median_sym_accuracy <- yardstick::new_numeric_metric(median_sym_accuracy,
                                                     direction = "minimize")

#' @rdname median_sym_accuracy
#' @export
median_sym_accuracy.data.frame <- function(data, truth, estimate, na_rm = TRUE,
                                           case_weights = NULL, ...) {
  yardstick::numeric_metric_summarizer(
    name = "median_sym_accuracy", fn = median_sym_accuracy_vec, data = data,
    truth = !!rlang::enquo(truth), estimate = !!rlang::enquo(estimate), na_rm = na_rm,
    case_weights = !!rlang::enquo(case_weights)
  )
}

#' @rdname median_sym_accuracy
#' @export
median_sym_accuracy_vec <- function(truth, estimate, na_rm = TRUE, case_weights = NULL, ...) {
  q <- log_ratios(truth, estimate, case_weights, na_rm)
  if (is.null(q)) {
    return(NA_real_)
  }
  100 * expm1(stats::median(abs(q)))
}

#' Symmetric signed percentage bias
#'
#' `sym_signed_bias()` is the symmetric signed percentage bias of Morley
#' et al. (2018),
#' \deqn{100\, \mathrm{sign}(M)\,(e^{|M|} - 1), \quad M = \mathrm{median}\,\log(\hat y / y)}
#' Positive values mean systematic over-estimation and negative values
#' under-estimation, by the same factor in either direction. The ideal
#' value is 0.
#'
#' @inheritParams median_sym_accuracy
#'
#' @return For the data frame method, a tibble with columns `.metric`,
#'   `.estimator` and `.estimate`. For `sym_signed_bias_vec()`, a single
#'   number.
#' @inherit median_sym_accuracy references
#' @family tidypopr metrics
#' @export
#' @examples
#' counts <- tibble::tibble(observed = c(10, 50, 200, 800),
#'                          predicted = c(12, 40, 260, 700))
#' sym_signed_bias(counts, observed, predicted)
sym_signed_bias <- function(data, ...) {
  UseMethod("sym_signed_bias")
}
sym_signed_bias <- yardstick::new_numeric_metric(sym_signed_bias, direction = "zero")

#' @rdname sym_signed_bias
#' @export
sym_signed_bias.data.frame <- function(data, truth, estimate, na_rm = TRUE,
                                       case_weights = NULL, ...) {
  yardstick::numeric_metric_summarizer(
    name = "sym_signed_bias", fn = sym_signed_bias_vec, data = data,
    truth = !!rlang::enquo(truth), estimate = !!rlang::enquo(estimate), na_rm = na_rm,
    case_weights = !!rlang::enquo(case_weights)
  )
}

#' @rdname sym_signed_bias
#' @export
sym_signed_bias_vec <- function(truth, estimate, na_rm = TRUE, case_weights = NULL, ...) {
  q <- log_ratios(truth, estimate, case_weights, na_rm)
  if (is.null(q)) {
    return(NA_real_)
  }
  m <- stats::median(q)
  100 * sign(m) * expm1(abs(m))
}
