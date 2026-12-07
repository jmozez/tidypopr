# Unstructured population growth: model fitting, density dependence tests,
# Gompertz state-space models and simulation.

growth_models <- c("exponential", "logistic", "gompertz", "theta_logistic", "ricker",
                   "beverton_holt")

# Expected log growth rate log(N[t+dt] / N[t]) for each model, given the
# parameter vector on its natural scale.
growth_rate_fun <- function(model, par, n, dt = 1) {
  r <- par[["r"]]
  switch(model,
    exponential = r * dt,
    logistic = {
      g <- 1 + r * (1 - n / par[["K"]])
      ifelse(g > 0, dt * log(pmax(g, 1e-300)), -Inf)
    },
    gompertz = {
      k <- par[["K"]]
      a <- exp(-r * dt)
      (1 - a) * (log(k) - log(n))
    },
    theta_logistic = r * dt * (1 - (n / par[["K"]])^par[["theta"]]),
    ricker = r * dt * (1 - n / par[["K"]]),
    beverton_holt = {
      lam <- exp(r * dt)
      log(lam) - log(1 + (lam - 1) * n / par[["K"]])
    }
  )
}

growth_par_names <- function(model) {
  switch(model,
    exponential = "r",
    theta_logistic = c("r", "K", "theta"),
    c("r", "K")
  )
}

# Map an unconstrained vector to natural-scale parameters.
growth_unpack <- function(model, z) {
  nm <- growth_par_names(model)
  par <- stats::setNames(numeric(length(nm)), nm)
  par[["r"]] <- z[[1]]
  if ("K" %in% nm) par[["K"]] <- exp(z[[2]])
  if ("theta" %in% nm) par[["theta"]] <- exp(z[[3]])
  par
}

growth_pack <- function(par) {
  z <- par[["r"]]
  if ("K" %in% names(par)) z <- c(z, log(par[["K"]]))
  if ("theta" %in% names(par)) z <- c(z, log(par[["theta"]]))
  z
}

growth_series <- function(time, n) {
  o <- order(time)
  time <- time[o]
  n <- n[o]
  ok <- !is.na(n) & n > 0
  time <- time[ok]
  n <- n[ok]
  k <- length(n)
  if (k < 4L) {
    cli::cli_abort("A growth model needs at least four positive counts in each series.",
                   call = NULL)
  }
  data.frame(
    time = time[-k], n = n[-k], n_next = n[-1], dt = diff(time),
    growth_rate = log(n[-1] / n[-k])
  )
}

fit_growth_one <- function(model, d) {
  sse <- function(z) {
    pred <- growth_rate_fun(model, growth_unpack(model, z), d$n, d$dt)
    val <- sum((d$growth_rate - pred)^2)
    if (!is.finite(val)) 1e10 else val
  }
  r0 <- max(stats::median(d$growth_rate / d$dt) * 2, 0.2)
  kmax <- max(c(d$n, d$n_next))
  starts <- switch(model,
    exponential = list(mean(d$growth_rate / d$dt)),
    theta_logistic = lapply(c(0.5, 1, 2), function(th) {
      c(r0, log(kmax), log(th))
    }),
    lapply(c(0.5, 1, 2), function(f) c(r0, log(kmax * f)))
  )
  fits <- lapply(starts, function(s) {
    tryCatch(stats::optim(s, sse, method = if (length(s) == 1L) "BFGS" else "Nelder-Mead",
                          control = list(maxit = 5000, reltol = 1e-12)),
             error = function(e) NULL)
  })
  fits <- Filter(Negate(is.null), fits)
  best <- fits[[which.min(vapply(fits, `[[`, numeric(1), "value"))]]
  if (length(best$par) > 1L) {
    best <- stats::optim(best$par, sse, method = "BFGS",
                         control = list(maxit = 2000, reltol = 1e-14))
  }
  n_obs <- nrow(d)
  k <- length(best$par) + 1L
  sigma2 <- best$value / n_obs
  loglik <- -n_obs / 2 * (log(2 * pi * sigma2) + 1)
  par <- growth_unpack(model, best$par)
  nll <- function(z) sse(z) / (2 * sigma2)
  hess <- num_hessian(nll, best$par)
  vc <- hessian_vcov(hess)
  # Delta method back to the natural scale.
  grad <- c(1, par[setdiff(names(par), "r")])
  se <- sqrt(pmax(diag(vc), 0)) * abs(grad)
  fitted <- growth_rate_fun(model, par, d$n, d$dt)
  list(
    model = model, par = par, se = se, z = best$par, vcov = vc, sigma = sqrt(sigma2),
    loglik = loglik, k = k, n_obs = n_obs,
    aicc = -2 * loglik + 2 * k + 2 * k * (k + 1) / max(n_obs - k - 1, 1),
    data = cbind(d, .fitted = fitted, .resid = d$growth_rate - fitted)
  )
}

#' Fit unstructured population growth models
#'
#' `pop_growth_fit()` fits one or more classic models of population growth
#' to a census time series by least squares on the per-capita (log) growth
#' rate, \eqn{r_t = \log(N_{t+\Delta t} / N_t)}. Unequal intervals
#' \eqn{\Delta t} are allowed: they are handled exactly for the
#' exponential, Gompertz and Beverton-Holt models and by scaling the
#' one-step rate for the others. When several
#' models are given, they are ranked by AICc within each series.
#'
#' The models, on the scale of the expected log growth rate over one time
#' unit, are:
#' * `"exponential"`: \eqn{r}.
#' * `"logistic"`: the discrete logistic, \eqn{\log[1 + r(1 - N/K)]}
#'   (May, 1974).
#' * `"gompertz"`: \eqn{(1 - e^{-r})(\log K - \log N)}.
#' * `"theta_logistic"`: \eqn{r[1 - (N/K)^\theta]} (Gilpin and Ayala, 1973).
#' * `"ricker"`: \eqn{r(1 - N/K)} (Ricker, 1954).
#' * `"beverton_holt"`: \eqn{r - \log[1 + (e^r - 1) N / K]} (Beverton and
#'   Holt, 1957), which is also the exact one-step solution of the
#'   continuous-time logistic equation.
#'
#' This is a process-error fit. For data with marked sampling error, see
#' [pop_gompertz_ss()].
#'
#' @param .data A data frame or tibble with one row per census.
#' @param time,n <[`tidy-select`][dplyr::dplyr_tidy_select]> Columns with
#'   the census time and the abundance (counts, densities or an index).
#' @param model One or more of `"exponential"`, `"logistic"`, `"gompertz"`,
#'   `"theta_logistic"`, `"ricker"` and `"beverton_holt"`.
#' @param .by <[`tidy-select`][dplyr::dplyr_tidy_select]> Optional columns
#'   identifying separate series.
#'
#' @return A `<pop_result>` with one row per series and model, with
#'   columns `model`, `r`, `K`, `theta`, `sigma` (residual standard
#'   deviation of the growth rate), `n_obs`, `loglik`, `aicc`, `delta_aicc`
#'   and `weight` (Akaike weight). Use [tidy()][tidy.pop_result] for
#'   standard errors and [augment()][augment.pop_result] for fitted growth
#'   rates.
#' @references May, R. M. (1974). Biological populations with nonoverlapping
#'   generations: stable points, stable cycles, and chaos. *Science*, 186,
#'   645-647. \doi{10.1126/science.186.4164.645}
#'
#'   Ricker, W. E. (1954). Stock and recruitment. *Journal of the
#'   Fisheries Research Board of Canada*, 11, 559-623. \doi{10.1139/f54-039}
#'
#'   Gilpin, M. E. and Ayala, F. J. (1973). Global models of growth and
#'   competition. *PNAS*, 70, 3590-3593. \doi{10.1073/pnas.70.12.3590}
#'
#'   Burnham, K. P. and Anderson, D. R. (2002). *Model Selection and
#'   Multimodel Inference*. 2nd edition. Springer.
#' @family growth
#' @export
#' @examples
#' fits <- pop_growth_fit(lynx_hudson, year, trappings,
#'                        model = c("exponential", "ricker", "gompertz", "theta_logistic"))
#' fits
#' tidy(fits)
pop_growth_fit <- function(.data, time, n, model = "logistic", .by = NULL) {
  check_data_frame(.data)
  time_col <- select_one(.data, {{ time }}, arg = "time")
  n_col <- select_one(.data, {{ n }}, arg = "n")
  by <- select_by(.data, {{ .by }})
  check_numeric_col(.data, time_col, "time")
  check_numeric_col(.data, n_col, "n")
  model <- unique(rlang::arg_match(model, growth_models, multiple = TRUE))
  sp <- split_rows(.data, by)
  fits <- list()
  rows <- list()
  for (g in seq_along(sp$rows)) {
    d <- growth_series(.data[[time_col]][sp$rows[[g]]], .data[[n_col]][sp$rows[[g]]])
    gf <- lapply(model, fit_growth_one, d = d)
    aicc <- vapply(gf, `[[`, numeric(1), "aicc")
    delta <- aicc - min(aicc)
    w <- exp(-delta / 2) / sum(exp(-delta / 2))
    key <- sp$key[g, , drop = FALSE]
    rows[[g]] <- tibble::tibble(
      model = model,
      r = vapply(gf, function(f) f$par[["r"]], numeric(1)),
      K = vapply(gf, function(f) unname(f$par["K"]), numeric(1)),
      theta = vapply(gf, function(f) {
        if (f$model == "theta_logistic") f$par[["theta"]] else NA_real_
      }, numeric(1)),
      sigma = vapply(gf, `[[`, numeric(1), "sigma"),
      n_obs = vapply(gf, `[[`, integer(1), "n_obs"),
      loglik = vapply(gf, `[[`, numeric(1), "loglik"),
      aicc = aicc, delta_aicc = delta, weight = w
    )
    for (f in gf) {
      f$key <- key
      fits[[length(fits) + 1L]] <- f
    }
  }
  out <- bind_key(sp$key, rows)
  new_pop_result(out, "growth",
                 meta = list(fits = fits, by = by, time_col = time_col, n_col = n_col),
                 required = c(by, "model"))
}

#' Simulate unstructured population growth
#'
#' `pop_growth_sim()` projects one of the models in [pop_growth_fit()]
#' forward in time, with optional log-normal environmental noise
#' (process error) and Poisson or log-normal observation error.
#'
#' @param model One of the models in [pop_growth_fit()].
#' @param n0 Starting abundance.
#' @param years Number of time steps to project.
#' @param r,K,theta Model parameters (as in [pop_growth_fit()]).
#' @param sigma Standard deviation of the log-normal process noise.
#' @param obs Observation model: `"none"`, `"poisson"` or `"lognormal"`.
#' @param tau Standard deviation of log-normal observation error.
#' @param nsim Number of replicate trajectories.
#'
#' @return A tibble with columns `sim`, `time`, `n` (true abundance) and,
#'   when `obs` is not `"none"`, `observed`.
#' @family growth
#' @export
#' @examples
#' set.seed(1)
#' pop_growth_sim("ricker", n0 = 10, years = 30, r = 1.2, K = 100, sigma = 0.1)
pop_growth_sim <- function(model = "ricker", n0 = 10, years = 50, r = 0.5, K = 100,
                           theta = 1, sigma = 0, obs = c("none", "poisson", "lognormal"),
                           tau = 0.1, nsim = 1) {
  model <- rlang::arg_match(model, growth_models)
  obs <- rlang::arg_match(obs)
  check_positive_number(n0)
  check_whole_number(years)
  check_whole_number(nsim)
  check_positive_number(sigma, allow_zero = TRUE)
  par <- c(r = r, K = K, theta = theta)
  sims <- lapply(seq_len(nsim), function(s) {
    n <- numeric(years + 1L)
    n[1] <- n0
    for (t in seq_len(years)) {
      g <- growth_rate_fun(model, par, n[t]) + stats::rnorm(1, 0, sigma)
      n[t + 1L] <- if (n[t] > 0) n[t] * exp(g) else 0
    }
    out <- tibble::tibble(sim = s, time = 0:years, n = n)
    if (obs == "poisson") out$observed <- stats::rpois(length(n), n)
    if (obs == "lognormal") out$observed <- n * exp(stats::rnorm(length(n), 0, tau))
    out
  })
  vctrs::vec_rbind(!!!sims)
}

# ---- density dependence -----------------------------------------------------

#' Test for density dependence
#'
#' `pop_density_test()` performs the parametric bootstrap likelihood ratio
#' test of Dennis and Taper (1994). The null model is a random walk with
#' drift, \eqn{r_t = a + \varepsilon_t}, and the alternative adds density
#' dependence, \eqn{r_t = a + b N_t} (Ricker form) or
#' \eqn{r_t = a + b \log N_t} (Gompertz form). Series are simulated under
#' the fitted null model to build the distribution of the signed root of
#' the likelihood ratio, which avoids the bias of ordinary regression tests
#' of \eqn{r_t} on \eqn{N_t}.
#'
#' @inheritParams pop_growth_fit
#' @param form `"ricker"` (density measured as \eqn{N}) or `"gompertz"`
#'   (density measured as \eqn{\log N}).
#' @param nboot Number of bootstrap series.
#'
#' @return A `<pop_result>` with one row per series and columns `form`,
#'   `a`, `b` (the density-dependence slope; negative values mean negative
#'   feedback), `lr` (the likelihood ratio statistic), `p_value` (one-sided
#'   bootstrap), `n_obs` and `nboot`.
#' @references Dennis, B. and Taper, M. L. (1994). Density dependence in
#'   time series observations of natural populations: estimation and
#'   testing. *Ecological Monographs*, 64, 205-224. \doi{10.2307/2937041}
#' @family growth
#' @export
#' @examples
#' set.seed(4)
#' pop_density_test(lynx_hudson, year, trappings, form = "gompertz", nboot = 199)
pop_density_test <- function(.data, time, n, form = c("ricker", "gompertz"), nboot = 999,
                             .by = NULL) {
  check_data_frame(.data)
  time_col <- select_one(.data, {{ time }}, arg = "time")
  n_col <- select_one(.data, {{ n }}, arg = "n")
  by <- select_by(.data, {{ .by }})
  form <- rlang::arg_match(form)
  check_whole_number(nboot, min = 19)
  dd_stat <- function(n) {
    k <- length(n)
    r <- log(n[-1] / n[-k])
    x <- if (form == "ricker") n[-k] else log(n[-k])
    if (any(!is.finite(r)) || stats::var(x) == 0) {
      return(c(a0 = NA, s0 = NA, a = NA, b = NA, lr = NA, signed = NA))
    }
    m1 <- stats::lm.fit(cbind(1, x), r)
    sse1 <- sum(m1$residuals^2)
    sse0 <- sum((r - mean(r))^2)
    q <- length(r)
    lr <- q * log(sse0 / sse1)
    b <- m1$coefficients[[2]]
    c(a0 = mean(r), s0 = sqrt(sse0 / q), a = m1$coefficients[[1]], b = b, lr = lr,
      signed = -sign(b) * sqrt(max(lr, 0)))
  }
  out <- by_group(.data, by, function(d) {
    o <- order(d[[time_col]])
    n <- as.numeric(d[[n_col]][o])
    n <- n[!is.na(n)]
    if (length(n) < 5L || any(n <= 0)) {
      cli::cli_abort("Each series needs at least five positive counts.", call = NULL)
    }
    obs <- dd_stat(n)
    boot <- vapply(seq_len(nboot), function(i) {
      steps <- stats::rnorm(length(n) - 1L, obs[["a0"]], obs[["s0"]])
      dd_stat(n[1] * exp(c(0, cumsum(steps))))[["signed"]]
    }, numeric(1))
    boot <- boot[is.finite(boot)]
    tibble::tibble(
      form = form, a = obs[["a"]], b = obs[["b"]], lr = obs[["lr"]],
      p_value = (1 + sum(boot >= obs[["signed"]])) / (1 + length(boot)),
      n_obs = length(n) - 1L, nboot = length(boot)
    )
  })
  new_pop_result(out, "density_test", meta = list(by = by), required = "p_value")
}

# ---- Gompertz state-space ---------------------------------------------------

# Kalman filter for X[t] = a + c X[t-1] + e (sd sigma), Y[t] = X[t] + f (sd tau).
gss_filter <- function(par, y) {
  a <- par[[1]]
  cc <- par[[2]]
  s2 <- par[[3]]^2
  t2 <- par[[4]]^2
  n <- length(y)
  m <- a / (1 - cc)
  p <- s2 / (1 - cc^2)
  ll <- 0
  mf <- pf <- mp <- pp <- numeric(n)
  for (t in seq_len(n)) {
    if (t > 1L) {
      m <- a + cc * mf[t - 1L]
      p <- cc^2 * pf[t - 1L] + s2
    }
    mp[t] <- m
    pp[t] <- p
    if (is.na(y[t])) {
      mf[t] <- m
      pf[t] <- p
    } else {
      f <- p + t2
      ll <- ll + stats::dnorm(y[t], m, sqrt(f), log = TRUE)
      gain <- p / f
      mf[t] <- m + gain * (y[t] - m)
      pf[t] <- (1 - gain) * p
    }
  }
  # Rauch-Tung-Striebel smoother.
  ms <- mf
  ps <- pf
  if (n > 1L) {
    for (t in (n - 1L):1L) {
      j <- pf[t] * cc / pp[t + 1L]
      ms[t] <- mf[t] + j * (ms[t + 1L] - mp[t + 1L])
      ps[t] <- pf[t] + j^2 * (ps[t + 1L] - pp[t + 1L])
    }
  }
  list(loglik = ll, smooth = ms, smooth_var = ps)
}

gss_unpack <- function(z, obs_error) {
  c(z[[1]], tanh(z[[2]]), exp(z[[3]]), if (obs_error) exp(z[[4]]) else 0)
}

complete_series <- function(time, n) {
  o <- order(time)
  time <- time[o]
  n <- n[o]
  step <- min(diff(time))
  idx <- (time - time[1]) / step
  if (any(abs(idx - round(idx)) > 1e-8)) {
    cli::cli_abort("Census times must lie on a regular grid (gaps are allowed).", call = NULL)
  }
  full <- seq(time[1], time[length(time)], by = step)
  y <- rep(NA_real_, length(full))
  y[round(idx) + 1L] <- n
  list(time = full, n = y)
}

#' Gompertz state-space model with process and observation error
#'
#' `pop_gompertz_ss()` fits the stochastic Gompertz state-space model of
#' Dennis et al. (2006) by maximum likelihood with the Kalman filter. On
#' the log scale, \eqn{X_t = a + c X_{t-1} + E_t} with process noise
#' \eqn{E_t \sim N(0, \sigma^2)}, and the observed log abundance is
#' \eqn{Y_t = X_t + F_t} with sampling error \eqn{F_t \sim N(0, \tau^2)}.
#' The strength of density dependence is \eqn{1 - c} (0 means none) and
#' the stationary mean abundance is \eqn{\exp[a / (1 - c)]}. Missing years
#' are allowed. Smoothed abundances are returned by
#' [augment()][augment.pop_result].
#'
#' @inheritParams pop_growth_fit
#' @param obs_error Estimate observation error? `FALSE` fits the
#'   process-error-only model (\eqn{\tau = 0}).
#'
#' @return A `<pop_result>` with one row per series and columns `a`, `c`,
#'   `sigma`, `tau`, `density_dependence` (\eqn{1 - c}), `stationary_mean`,
#'   `loglik`, `aic` and `n_obs`. [tidy()][tidy.pop_result] gives standard
#'   errors on the working scale back-transformed to confidence limits.
#' @references Dennis, B., Ponciano, J. M., Lele, S. R., Taper, M. L. and
#'   Staples, D. F. (2006). Estimating density dependence, process noise,
#'   and observation error. *Ecological Monographs*, 76, 323-341.
#'   \doi{10.1890/0012-9615(2006)76[323:EDDPNA]2.0.CO;2}
#' @family growth
#' @export
#' @examples
#' fit <- pop_gompertz_ss(lynx_hudson, year, trappings)
#' fit
#' tidy(fit)
pop_gompertz_ss <- function(.data, time, n, obs_error = TRUE, .by = NULL) {
  check_data_frame(.data)
  time_col <- select_one(.data, {{ time }}, arg = "time")
  n_col <- select_one(.data, {{ n }}, arg = "n")
  by <- select_by(.data, {{ .by }})
  sp <- split_rows(.data, by)
  fits <- list()
  rows <- list()
  for (g in seq_along(sp$rows)) {
    i <- sp$rows[[g]]
    s <- complete_series(.data[[time_col]][i], .data[[n_col]][i])
    if (any(s$n <= 0, na.rm = TRUE)) {
      cli::cli_abort("Abundances must be positive for a log-scale model.")
    }
    y <- log(s$n)
    nll <- function(z) {
      v <- -gss_filter(gss_unpack(z, obs_error), y)$loglik
      if (is.finite(v)) v else 1e10
    }
    ok <- !is.na(y)
    ar <- stats::lm.fit(cbind(1, y[ok][-sum(ok)]), y[ok][-1])
    c0 <- min(max(ar$coefficients[[2]], 0.05), 0.95)
    a0 <- mean(y, na.rm = TRUE) * (1 - c0)
    sd0 <- stats::sd(ar$residuals)
    starts <- if (obs_error) {
      list(c(a0, atanh(c0), log(sd0 * 0.7), log(sd0 * 0.7)),
           c(a0, atanh(c0), log(sd0), log(sd0 * 0.1)),
           c(a0, atanh(c0), log(sd0 * 0.3), log(sd0)))
    } else {
      list(c(a0, atanh(c0), log(sd0)))
    }
    opt <- lapply(starts, function(st) {
      stats::optim(st, nll, method = "BFGS", control = list(maxit = 2000, reltol = 1e-12))
    })
    best <- opt[[which.min(vapply(opt, `[[`, numeric(1), "value"))]]
    par <- gss_unpack(best$par, obs_error)
    hess <- num_hessian(nll, best$par)
    vc <- hessian_vcov(hess)
    se_z <- sqrt(pmax(diag(vc), 0))
    filt <- gss_filter(par, y)
    k <- length(best$par)
    key <- sp$key[g, , drop = FALSE]
    rows[[g]] <- tibble::tibble(
      a = par[1], c = par[2], sigma = par[3], tau = par[4],
      density_dependence = 1 - par[2], stationary_mean = exp(par[1] / (1 - par[2])),
      loglik = -best$value, aic = 2 * best$value + 2 * k, n_obs = sum(ok)
    )
    fits[[g]] <- list(
      key = key, z = best$par, se_z = se_z, par = par, obs_error = obs_error,
      data = tibble::tibble(time = s$time, n = s$n, log_n = y, .fitted = exp(filt$smooth),
                            .se_log = sqrt(filt$smooth_var))
    )
  }
  out <- bind_key(sp$key, rows)
  new_pop_result(out, "gompertz_ss", meta = list(fits = fits, by = by), required = c(by, "c"))
}

# ---- count-based PVA --------------------------------------------------------

diffusion_cdf <- function(mu, sigma2, d, horizon) {
  if (d <= 0) {
    return(rep(1, length(horizon)))
  }
  s <- sqrt(sigma2 * horizon)
  # Work on the log scale to avoid overflow in exp(-2 mu d / sigma2).
  term2 <- exp(-2 * mu * d / sigma2 + stats::pnorm((-d + mu * horizon) / s, log.p = TRUE))
  pmin(1, stats::pnorm((-d - mu * horizon) / s) + term2)
}
