# broom-style tidy(), glance() and augment() methods.

# Fits whose key (and model, where relevant) is still present in `x`.
active_fits <- function(x, with_model = FALSE) {
  meta <- pop_meta(x)
  fits <- meta$fits
  by <- meta$by %||% character()
  cols <- c(by, if (with_model) "model")
  if (length(cols) == 0L || !all(cols %in% names(x))) {
    return(fits)
  }
  present <- tibble::as_tibble(strip_pop(x))[cols]
  keep <- vapply(fits, function(f) {
    key <- f$key
    if (with_model) key <- vctrs::vec_cbind(key, tibble::tibble(model = f$model))
    vctrs::vec_in(key[cols], present)
  }, logical(1))
  fits[keep]
}

with_fit_key <- function(fits, f) {
  rows <- lapply(fits, f)
  keys <- lapply(seq_along(fits), function(i) vctrs::vec_rep(fits[[i]]$key, nrow(rows[[i]])))
  keys <- vctrs::vec_rbind(!!!keys)
  out <- vctrs::vec_rbind(!!!rows)
  if (ncol(keys) == 0L) {
    return(tibble::as_tibble(out))
  }
  tibble::as_tibble(vctrs::vec_cbind(keys, out))
}

#' Tidy, glance and augment tidypopr results
#'
#' Summarise tidypopr analyses in the broom style. What each method
#' returns depends on the analysis:
#'
#' * `tidy()` gives parameter estimates with standard errors and
#'   confidence limits where available (growth models, Gompertz
#'   state-space models, vital rate regressions of IPMs, capture
#'   probabilities, CJS estimates, detection function parameters and the
#'   incidence function model). For other analyses it returns the result
#'   as a plain tibble.
#' * `glance()` gives one-row-per-fit summaries: the best growth model in
#'   each series, LTRE totals, bootstrap intervals for F-statistics, or a
#'   Wright-Fisher summary. For other analyses it returns the result as a
#'   plain tibble.
#' * `augment()` gives fitted values and residuals of growth models,
#'   smoothed abundances, extinction risk curves, IPM stable size
#'   distributions, patch-level IFM fits, isolation-by-distance pairs,
#'   per-locus bottleneck statistics and surplus production trajectories.
#'
#' @param x A `<pop_result>` or a fitted model object from tidypopr.
#' @param level Confidence level for `tidy()`.
#' @param ... Not used.
#'
#' @return A tibble.
#' @name tidy.pop_result
#' @examples
#' fit <- pop_growth_fit(lynx_hudson, year, trappings, model = c("ricker", "gompertz"))
#' tidy(fit)
#' glance(fit)
#' head(augment(fit))
NULL

#' @rdname tidy.pop_result
#' @exportS3Method generics::tidy
tidy.pop_result <- function(x, level = 0.95, ...) {
  meta <- pop_meta(x)
  z <- z_quantile(level)
  switch(meta$analysis,
    growth = with_fit_key(active_fits(x, with_model = TRUE), function(f) {
      est <- unname(f$par)
      tibble::tibble(model = f$model, term = names(f$par), estimate = est,
                     std.error = unname(f$se), conf.low = est - z * unname(f$se),
                     conf.high = est + z * unname(f$se))
    }),
    gompertz_ss = with_fit_key(active_fits(x), function(f) {
      zz <- f$z
      se <- f$se_z
      tr <- list(identity, tanh, exp, exp)
      k <- length(zz)
      terms <- c("a", "c", "sigma", "tau")[seq_len(k)]
      tibble::tibble(
        term = terms, estimate = f$par[seq_len(k)],
        conf.low = vapply(seq_len(k), function(i) tr[[i]](zz[i] - z * se[i]), numeric(1)),
        conf.high = vapply(seq_len(k), function(i) tr[[i]](zz[i] + z * se[i]), numeric(1))
      )
    }),
    closed = {
      p <- meta$probs
      if ("model" %in% names(x)) p <- p[p$model %in% x$model, , drop = FALSE]
      p
    },
    distance = {
      fits <- meta$fits
      if ("key" %in% names(x)) fits <- Filter(function(f) f$key %in% x$key, fits)
      vctrs::vec_rbind(!!!lapply(fits, function(f) {
        se <- sqrt(pmax(diag(f$vcov), 0))
        terms <- c("sigma", "shape")[seq_along(f$par)]
        tibble::tibble(key = f$key, term = terms, estimate = exp(f$par),
                       std.error = exp(f$par) * se, conf.low = exp(f$par - z * se),
                       conf.high = exp(f$par + z * se))
      }))
    },
    robust_design = meta$cjs,
    if (!is.null(meta$tidy)) meta$tidy else tibble::as_tibble(strip_pop(x))
  )
}

#' @rdname tidy.pop_result
#' @exportS3Method generics::glance
glance.pop_result <- function(x, ...) {
  meta <- pop_meta(x)
  if (identical(meta$analysis, "growth")) {
    df <- tibble::as_tibble(strip_pop(x))
    by <- meta$by
    best <- by_group(df, by, function(d) {
      d <- d[which.min(d$aicc), , drop = FALSE]
      d[setdiff(names(d), by)]
    })
    return(best)
  }
  if (!is.null(meta$glance)) {
    return(meta$glance)
  }
  tibble::as_tibble(strip_pop(x))
}

#' @rdname tidy.pop_result
#' @exportS3Method generics::augment
augment.pop_result <- function(x, ...) {
  meta <- pop_meta(x)
  switch(meta$analysis,
    growth = with_fit_key(active_fits(x, with_model = TRUE), function(f) {
      vctrs::vec_cbind(tibble::tibble(model = f$model), tibble::as_tibble(f$data))
    }),
    gompertz_ss = ,
    pva_matrix = with_fit_key(active_fits(x), function(f) f$data),
    if (!is.null(meta$augment)) {
      meta$augment
    } else {
      cli::cli_abort("{.fn augment} is not available for {.val {meta$analysis}} results.")
    }
  )
}
