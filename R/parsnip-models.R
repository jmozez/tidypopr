# A parsnip model specification for stock-recruitment relationships.

#' Stock-recruitment model
#'
#' `pop_stock_recruit()` defines a stock-recruitment (or density-dependent
#' reproduction) model for use with [parsnip::fit()], workflows and tuning.
#' The model takes one numeric predictor, the parental stock \eqn{S}, and
#' predicts recruits \eqn{R}, with multiplicative log-normal error. Two
#' engines are available:
#' * `"ricker"`: \eqn{R = a S e^{-bS}} (Ricker, 1954), fitted as the linear
#'   regression \eqn{\log(R/S) = \log a - bS};
#' * `"beverton_holt"`: \eqn{R = a S / (1 + bS)} (Beverton and Holt, 1957),
#'   fitted by non-linear least squares on the log scale.
#'
#' Predictions are medians, \eqn{\hat R}, on the original scale.
#'
#' @param mode A single character string for the type of model. The only
#'   possible value is `"regression"`.
#' @param engine `"ricker"` or `"beverton_holt"`.
#'
#' @return A model specification object with classes `pop_stock_recruit`
#'   and `model_spec`.
#' @references Ricker, W. E. (1954). Stock and recruitment. *Journal of the
#'   Fisheries Research Board of Canada*, 11, 559-623. \doi{10.1139/f54-039}
#'
#'   Beverton, R. J. H. and Holt, S. J. (1957). *On the Dynamics of
#'   Exploited Fish Populations*. Fishery Investigations Series II, 19.
#'   HMSO, London.
#' @family tidypopr models
#' @export
#' @examples
#' spec <- pop_stock_recruit(engine = "ricker")
#' spec
#' fitted <- parsnip::fit(spec, recruits ~ spawners, data = salmon_sim)
#' tidy(fitted$fit)
#' predict(fitted, new_data = data.frame(spawners = c(100, 500, 1000)))
pop_stock_recruit <- function(mode = "regression", engine = "ricker") {
  if (!identical(mode, "regression")) {
    cli::cli_abort("{.arg mode} must be {.val regression}.")
  }
  parsnip::new_model_spec(
    "pop_stock_recruit", args = list(), eng_args = NULL, mode = mode,
    user_specified_mode = !missing(mode), method = NULL, engine = engine,
    user_specified_engine = !missing(engine)
  )
}

#' @export
print.pop_stock_recruit <- function(x, ...) {
  cat("Stock-recruitment model specification (", x$mode, ")\n\n", sep = "")
  parsnip::model_printer(x, ...)
  if (!is.null(x$method$fit$args)) {
    cat("Model fit template:\n")
    print(parsnip::show_call(x))
  }
  invisible(x)
}

#' Fit function for stock-recruitment engines
#'
#' The engine fit function used by [pop_stock_recruit()]. It is exported
#' so that parsnip can call it, and can also be used directly with a
#' formula of the form `recruits ~ stock`.
#'
#' @param formula A formula with one numeric predictor.
#' @param data A data frame.
#' @param model `"ricker"` or `"beverton_holt"`.
#' @param ... Not used.
#' @param object A `pop_stock_recruit_fit` object.
#' @param new_data A data frame with the predictor column.
#'
#' @return `pop_stock_recruit_fit()` returns an object of class
#'   `pop_stock_recruit_fit`. The `predict()` method returns a numeric
#'   vector.
#' @export
#' @examples
#' fit <- pop_stock_recruit_fit(recruits ~ spawners, salmon_sim, model = "beverton_holt")
#' fit
#' predict(fit, data.frame(spawners = 400))
pop_stock_recruit_fit <- function(formula, data, model = c("ricker", "beverton_holt"), ...) {
  model <- rlang::arg_match(model)
  processed <- hardhat::mold(formula, data,
    blueprint = hardhat::default_formula_blueprint(intercept = FALSE, indicators = "none")
  )
  s <- processed$predictors
  r <- processed$outcomes
  if (ncol(s) != 1L || !is.numeric(s[[1]])) {
    cli::cli_abort("A stock-recruitment model needs exactly one numeric predictor (the stock).")
  }
  if (ncol(r) != 1L || !is.numeric(r[[1]])) {
    cli::cli_abort("A stock-recruitment model needs one numeric outcome (recruits).")
  }
  sv <- s[[1]]
  rv <- r[[1]]
  if (any(sv <= 0) || any(rv <= 0)) cli::cli_abort("Stock and recruits must be positive.")
  if (model == "ricker") {
    m <- stats::lm(log(rv / sv) ~ sv)
    cf <- summary(m)$coefficients
    est <- c(a = exp(cf[1, 1]), b = -cf[2, 1])
    se <- c(a = exp(cf[1, 1]) * cf[1, 2], b = cf[2, 2])
    sigma <- summary(m)$sigma
    n_par <- 3L
    ll <- as.numeric(stats::logLik(m))
  } else {
    lin <- stats::lm(I(1 / rv) ~ I(1 / sv))
    a0 <- 1 / max(stats::coef(lin)[2], 1e-8)
    b0 <- max(stats::coef(lin)[1] * a0, 1e-8)
    m <- stats::nls(log(rv) ~ la + log(sv) - log(1 + exp(lb) * sv),
                    start = list(la = log(a0), lb = log(b0)),
                    control = stats::nls.control(maxiter = 200, warnOnly = TRUE))
    cf <- summary(m)$coefficients
    est <- c(a = exp(cf[1, 1]), b = exp(cf[2, 1]))
    se <- est * cf[, 2]
    sigma <- summary(m)$sigma
    n_par <- 3L
    ll <- as.numeric(stats::logLik(m))
  }
  structure(
    list(model = model, estimate = est, std.error = se, sigma = sigma, n = length(sv),
         loglik = ll, n_par = n_par, blueprint = processed$blueprint,
         predictor = names(s), outcome = names(r)),
    class = "pop_stock_recruit_fit"
  )
}

sr_predict <- function(model, est, s) {
  if (model == "ricker") est[["a"]] * s * exp(-est[["b"]] * s) else
    est[["a"]] * s / (1 + est[["b"]] * s)
}

#' @rdname pop_stock_recruit_fit
#' @export
predict.pop_stock_recruit_fit <- function(object, new_data, ...) {
  processed <- hardhat::forge(new_data, object$blueprint)
  sr_predict(object$model, object$estimate, processed$predictors[[1]])
}

#' @export
print.pop_stock_recruit_fit <- function(x, ...) {
  cat("Stock-recruitment fit (", x$model, ") of `", x$outcome, "` on `", x$predictor, "`\n",
      sep = "")
  print(tibble::tibble(term = names(x$estimate), estimate = unname(x$estimate),
                       std.error = unname(x$std.error)), ...)
  invisible(x)
}

#' @rdname tidy.pop_result
#' @exportS3Method generics::tidy
tidy.pop_stock_recruit_fit <- function(x, ...) {
  tibble::tibble(term = names(x$estimate), estimate = unname(x$estimate),
                 std.error = unname(x$std.error))
}

#' @rdname tidy.pop_result
#' @exportS3Method generics::glance
glance.pop_stock_recruit_fit <- function(x, ...) {
  s_peak <- if (x$model == "ricker") 1 / x$estimate[["b"]] else Inf
  r_max <- if (x$model == "ricker") {
    x$estimate[["a"]] / (x$estimate[["b"]] * exp(1))
  } else {
    x$estimate[["a"]] / x$estimate[["b"]]
  }
  tibble::tibble(model = x$model, sigma = x$sigma, nobs = x$n, logLik = x$loglik,
                 AIC = -2 * x$loglik + 2 * x$n_par, stock_at_peak = s_peak,
                 max_recruits = r_max)
}

make_pop_stock_recruit <- function() {
  current <- parsnip::get_model_env()
  if ("pop_stock_recruit" %in% current$models) {
    return(invisible(FALSE))
  }
  parsnip::set_new_model("pop_stock_recruit")
  parsnip::set_model_mode("pop_stock_recruit", "regression")
  for (eng in c("ricker", "beverton_holt")) {
    parsnip::set_model_engine("pop_stock_recruit", mode = "regression", eng = eng)
    parsnip::set_dependency("pop_stock_recruit", eng = eng, pkg = "tidypopr",
                            mode = "regression")
    parsnip::set_fit(
      model = "pop_stock_recruit", eng = eng, mode = "regression",
      value = list(
        interface = "formula", protect = c("formula", "data"),
        func = c(pkg = "tidypopr", fun = "pop_stock_recruit_fit"),
        defaults = list(model = eng)
      )
    )
    parsnip::set_encoding(
      model = "pop_stock_recruit", eng = eng, mode = "regression",
      options = list(predictor_indicators = "none", compute_intercept = FALSE,
                     remove_intercept = FALSE, allow_sparse_x = FALSE)
    )
    parsnip::set_pred(
      model = "pop_stock_recruit", eng = eng, mode = "regression", type = "numeric",
      value = list(
        pre = NULL, post = NULL, func = c(fun = "predict"),
        args = list(object = rlang::expr(object$fit), new_data = rlang::expr(new_data))
      )
    )
  }
  invisible(TRUE)
}
