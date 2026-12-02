#' Fit population growth models to counts
#'
#' Fits exponential, logistic and Gompertz growth curves to a time series of
#' counts by maximum likelihood, with a Poisson likelihood so the models can
#' be compared by AIC. Standard errors come from the observed information,
#' inflated by the Pearson dispersion when the counts vary more than a
#' Poisson allows (quasi-likelihood; McCullagh and Nelder 1989).
#'
#' The models, with time `t` measured from the first count:
#' * exponential: \eqn{N(t) = N_0 e^{rt}}
#' * logistic: \eqn{N(t) = K / (1 + (K/N_0 - 1) e^{-rt})}
#' * Gompertz: \eqn{N(t) = K \exp(\log(N_0/K) e^{-rt})}
#'
#' @param data A data frame with one row per count.
#' @param time,count Columns with the time and the count (non-negative).
#' @param model One or more of `"exponential"`, `"logistic"` and `"gompertz"`.
#' @param .by Optional grouping columns: a separate fit for each group.
#' @param level Confidence level for the intervals.
#' @return A `pop_growth` tibble with one row per group and model: the
#'   initial size `N0`, the intrinsic rate of increase `r` and the carrying
#'   capacity `K` with confidence limits, the doubling time (exponential),
#'   the log-likelihood, AIC, `delta_aic` within each group and the
#'   dispersion. [augment()] gives the fitted curves and [autoplot()] draws
#'   them.
#' @references McCullagh P, Nelder JA (1989). *Generalized Linear Models*,
#'   2nd edition. Chapman and Hall.
#' @examples
#' fits <- pop_growth(cultures, day, count, .by = culture)
#' fits
#' autoplot(fits)
#' @export
pop_growth <- function(data, time, count, model = c("exponential", "logistic", "gompertz"),
                       .by = NULL, level = 0.95) {
  check_df(data)
  check_prob(level, "level")
  model <- rlang::arg_match(model, multiple = TRUE)
  tcol <- pop_col(data, rlang::enquo(time), "time")
  ycol <- pop_col(data, rlang::enquo(count), "count")
  by <- pop_by(data, rlang::enquo(.by))
  y_all <- data[[ycol]]
  if (!is.numeric(y_all) || any(y_all < 0, na.rm = TRUE)) {
    cli::cli_abort("{.arg count} must be non-negative numbers.", call = NULL)
  }
  rows <- list()
  curves <- list()
  for (g in pop_split(data, by)) {
    d <- g$data[stats::complete.cases(g$data[c(tcol, ycol)]), ]
    if (nrow(d) < 4) cli::cli_abort("Each series needs at least 4 counts.", call = NULL)
    tt <- as.numeric(d[[tcol]])
    t0 <- min(tt)
    for (m in model) {
      f <- growth_fit(tt - t0, d[[ycol]], m, level)
      rows[[length(rows) + 1]] <- with_key(g$key, dplyr::bind_cols(tibble::tibble(model = m, n = nrow(d)), f$row))
      grid <- seq(min(tt), max(tt), length.out = 200)
      curves[[length(curves) + 1]] <- with_key(g$key,
        tibble::tibble(model = m, time = grid, .fitted = f$predict(grid - t0))
      )
    }
  }
  out <- dplyr::bind_rows(rows)
  out <- dplyr::mutate(out, delta_aic = .data$aic - min(.data$aic), .by = dplyr::all_of(by), .after = "aic")
  new_pop_tbl(out, "pop_growth",
    curves = dplyr::bind_rows(curves), observed = tibble::as_tibble(data[c(by, tcol, ycol)]),
    cols = c(time = tcol, count = ycol), by = by, level = level
  )
}

growth_mu <- function(m) {
  switch(m,
    exponential = function(p, t) exp(p[1] + p[2] * t),
    logistic = function(p, t) {
      k <- exp(p[3])
      k / (1 + (k / exp(p[1]) - 1) * exp(-p[2] * t))
    },
    gompertz = function(p, t) {
      k <- exp(p[3])
      k * exp((p[1] - p[3]) * exp(-p[2] * t))
    }
  )
}

growth_fit <- function(t, y, m, level) {
  mu <- growth_mu(m)
  nll <- function(p) {
    v <- mu(p, t)
    if (any(!is.finite(v)) || any(v <= 0)) return(1e100)
    -sum(stats::dpois(y, v, log = TRUE))
  }
  e <- stats::glm(y ~ t, family = stats::poisson())
  start <- unname(stats::coef(e))
  if (m != "exponential") {
    start <- c(log(max(y[1], 0.5)), max(abs(start[2]), 0.05) * 2, log(max(y) * 1.1))
  }
  best <- NULL
  for (s in list(start, start * c(1, 0.5, 1)[seq_along(start)], start * c(1, 2, 1)[seq_along(start)])) {
    o <- stats::optim(s, nll, method = "BFGS", control = list(maxit = 2000, reltol = 1e-12))
    if (is.null(best) || o$value < best$value) best <- o
  }
  o <- stats::optim(best$par, nll, method = "Nelder-Mead", control = list(maxit = 5000, reltol = 1e-14))
  if (o$value < best$value) best <- o
  p <- best$par
  k <- length(p)
  fitted <- mu(p, t)
  phi <- sum((y - fitted)^2 / fitted) / max(length(y) - k, 1)
  h <- stats::optimHess(p, nll)
  vc <- tryCatch(solve(h) * max(phi, 1), error = function(e) matrix(NA_real_, k, k))
  se <- sqrt(pmax(diag(vc), 0))
  z <- z_level(level)
  row <- tibble::tibble(
    N0 = exp(p[1]), N0_low = exp(p[1] - z * se[1]), N0_high = exp(p[1] + z * se[1]),
    r = p[2], r_se = se[2], r_low = p[2] - z * se[2], r_high = p[2] + z * se[2],
    K = if (k == 3) exp(p[3]) else NA_real_,
    K_low = if (k == 3) exp(p[3] - z * se[3]) else NA_real_,
    K_high = if (k == 3) exp(p[3] + z * se[3]) else NA_real_,
    doubling_time = if (m == "exponential" && p[2] > 0) log(2) / p[2] else NA_real_,
    loglik = -best$value, aic = 2 * best$value + 2 * k, dispersion = phi,
    converged = best$convergence == 0
  )
  list(row = row, predict = function(tn) mu(p, tn))
}

#' @export
augment.pop_growth <- function(x, ...) {
  cols <- attr(x, "cols")
  obs <- attr(x, "observed")
  by <- attr(x, "by")
  out <- list()
  for (i in seq_len(nrow(x))) {
    key <- x[i, by, drop = FALSE]
    d <- if (length(by)) dplyr::semi_join(obs, key, by = by) else obs
    t0 <- min(d[[cols[["time"]]]], na.rm = TRUE)
    p <- c(log(x$N0[i]), x$r[i], if (!is.na(x$K[i])) log(x$K[i]))
    f <- growth_mu(x$model[i])(p, as.numeric(d[[cols[["time"]]]]) - t0)
    out[[i]] <- dplyr::mutate(d, model = x$model[i], .fitted = f,
      .resid = (d[[cols[["count"]]]] - f) / sqrt(f))
  }
  dplyr::bind_rows(out)
}

#' @export
glance.pop_growth <- function(x, ...) {
  by <- attr(x, "by")
  best <- dplyr::slice_min(tidy(x), .data$aic, n = 1, by = dplyr::all_of(by))
  dplyr::select(best, dplyr::all_of(by), best_model = "model", "n", "r", "K", "aic", "dispersion")
}

#' @export
autoplot.pop_growth <- function(object, ...) {
  cols <- attr(object, "cols")
  by <- attr(object, "by")
  obs <- attr(object, "observed")
  p <- ggplot2::ggplot() +
    ggplot2::geom_point(
      data = obs, ggplot2::aes(x = .data[[cols[["time"]]]], y = .data[[cols[["count"]]]]),
      colour = "grey30", size = 1.8
    ) +
    ggplot2::geom_line(
      data = attr(object, "curves"),
      ggplot2::aes(x = .data$time, y = .data$.fitted, colour = .data$model), linewidth = 0.9
    ) +
    ggplot2::scale_colour_manual(
      values = c(exponential = "#E69F00", logistic = "#0072B2", gompertz = "#009E73"),
      labels = c(exponential = "Exponential", logistic = "Logistic", gompertz = "Gompertz")
    ) +
    ggplot2::labs(x = cols[["time"]], y = cols[["count"]], colour = "Model") +
    ggplot2::theme_minimal(base_size = 11)
  if (length(by)) p <- p + ggplot2::facet_wrap(ggplot2::vars(!!!rlang::syms(by)), scales = "free_y")
  p
}
