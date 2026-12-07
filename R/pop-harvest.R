# Harvesting: maximum sustainable yield, surplus production models and
# harvest strategy simulation.

#' Maximum sustainable yield
#'
#' `pop_msy()` finds the maximum sustainable yield (MSY) of a growth model:
#' the largest annual surplus, \eqn{N e^{r_t(N)} - N}, over the stock size
#' \eqn{N}, together with the stock size that produces it
#' (\eqn{B_{MSY}}) and the corresponding harvest rate. It accepts either
#' parameter values or the fitted models from [pop_growth_fit()].
#'
#' @param x Optional `<pop_result>` from [pop_growth_fit()]. If given,
#'   MSY is computed for each fitted model with a carrying capacity.
#' @param model,r,K,theta Model and parameters, used when `x` is `NULL`
#'   (as in [pop_growth_fit()]).
#'
#' @return A tibble with columns `model`, `r`, `K`, `theta`, `b_msy`,
#'   `msy` and `u_msy` (the fraction of the post-growth stock harvested),
#'   plus any grouping columns of `x`.
#' @references Schaefer, M. B. (1954). Some aspects of the dynamics of
#'   populations important to the management of the commercial marine
#'   fisheries. *Bulletin of the Inter-American Tropical Tuna Commission*,
#'   1, 27-56.
#' @family harvesting
#' @export
#' @examples
#' pop_msy(model = "logistic", r = 0.4, K = 1000)
#' pop_growth_fit(lynx_hudson, year, trappings, model = c("ricker", "theta_logistic")) |>
#'   pop_msy()
pop_msy <- function(x = NULL, model = "logistic", r = NULL, K = NULL, theta = 1) {
  if (!is.null(x)) {
    if (!is_pop_result(x) || !identical(pop_meta(x)$analysis, "growth")) {
      cli::cli_abort("{.arg x} must come from {.fn pop_growth_fit}.")
    }
    keep <- !is.na(x$K)
    base <- tibble::as_tibble(strip_pop(x))[keep, , drop = FALSE]
    res <- lapply(seq_len(nrow(base)), function(i) {
      th <- if (is.na(base$theta[i])) 1 else base$theta[i]
      msy_one(base$model[i], base$r[i], base$K[i], th)
    })
    by <- pop_meta(x)$by
    return(tibble::as_tibble(vctrs::vec_cbind(base[by], vctrs::vec_rbind(!!!res))))
  }
  model <- rlang::arg_match(model, setdiff(growth_models, "exponential"))
  check_positive_number(r)
  check_positive_number(K)
  check_positive_number(theta)
  msy_one(model, r, K, theta)
}

msy_one <- function(model, r, K, theta) {
  par <- c(r = r, K = K, theta = theta)
  surplus <- function(n) n * exp(growth_rate_fun(model, par, n)) - n
  opt <- stats::optimize(surplus, c(1e-9 * K, K), maximum = TRUE, tol = 1e-10 * K)
  tibble::tibble(model = model, r = r, K = K, theta = if (model == "theta_logistic") theta else NA,
                 b_msy = opt$maximum, msy = opt$objective,
                 u_msy = opt$objective / (opt$maximum + opt$objective))
}

sp_growth <- function(model, b, r, k, shape) {
  switch(model,
    schaefer = r * b * (1 - b / k),
    fox = r * b * log(k / b),
    pella_tomlinson = r / shape * b * (1 - (b / k)^shape)
  )
}

sp_project <- function(model, r, k, b1, catch, shape) {
  n <- length(catch)
  b <- numeric(n)
  b[1] <- b1
  for (t in seq_len(n - 1L)) {
    b[t + 1L] <- max(b[t] + sp_growth(model, b[t], r, k, shape) - catch[t], 1e-6 * k)
  }
  b
}

sp_reference <- function(model, r, k, shape) {
  switch(model,
    schaefer = c(b_msy = k / 2, msy = r * k / 4, f_msy = r / 2),
    fox = c(b_msy = k / exp(1), msy = r * k / exp(1), f_msy = r),
    pella_tomlinson = {
      bm <- k * (1 + shape)^(-1 / shape)
      c(b_msy = bm, msy = r * bm / (1 + shape), f_msy = r / (1 + shape))
    }
  )
}

#' Surplus production (biomass dynamics) models
#'
#' `pop_surplus_production()` fits a surplus production model to a
#' fishery's catch series and an index of abundance (such as catch per
#' unit effort) with the observation-error estimator (Hilborn and Walters,
#' 1992). Biomass follows \eqn{B_{t+1} = B_t + g(B_t) - C_t}, with
#' Schaefer \eqn{g(B) = rB(1 - B/K)}, Fox \eqn{g(B) = rB\log(K/B)} or
#' Pella-Tomlinson \eqn{g(B) = (r/s)B[1 - (B/K)^s]} surplus production,
#' and the index is \eqn{I_t = q B_t e^{\varepsilon_t}}. The catchability
#' \eqn{q} and error variance are concentrated out of the likelihood. The
#' results include MSY reference points and the latest stock status.
#'
#' @param .data A data frame with one row per year.
#' @param time,catch,index <[`tidy-select`][dplyr::dplyr_tidy_select]>
#'   Columns with the year, the catch and the abundance index (`NA` where
#'   missing).
#' @param model `"schaefer"`, `"fox"` or `"pella_tomlinson"`.
#' @param shape Shape parameter \eqn{s} for the Pella-Tomlinson model.
#' @param b1_ratio Starting biomass as a fraction of \eqn{K}. `NULL`
#'   estimates it; the default 1 assumes an unfished stock.
#' @param .by <[`tidy-select`][dplyr::dplyr_tidy_select]> Optional columns
#'   identifying separate stocks.
#'
#' @return A `<pop_result>` with one row per stock and columns `model`,
#'   `r`, `K`, `q`, `b1_ratio`, `sigma`, `msy`, `b_msy`, `f_msy`,
#'   `b_status` (\eqn{B/B_{MSY}} in the last year), `f_status`
#'   (\eqn{F/F_{MSY}} in the last year), `loglik` and `aic`.
#'   [augment()][augment.pop_result] gives the biomass trajectory and
#'   `autoplot()` draws a Kobe plot.
#' @references Hilborn, R. and Walters, C. J. (1992). *Quantitative
#'   Fisheries Stock Assessment*. Chapman and Hall, New York.
#'   \doi{10.1007/978-1-4615-3598-0}
#'
#'   Pella, J. J. and Tomlinson, P. K. (1969). A generalized stock
#'   production model. *Bulletin of the Inter-American Tropical Tuna
#'   Commission*, 13, 419-496.
#' @family harvesting
#' @export
#' @examples
#' fit <- pop_surplus_production(fishery_sim, year, catch, cpue)
#' fit
#' autoplot(fit)
pop_surplus_production <- function(.data, time, catch, index,
                                   model = c("schaefer", "fox", "pella_tomlinson"),
                                   shape = 0.2, b1_ratio = 1, .by = NULL) {
  check_data_frame(.data)
  t_col <- select_one(.data, {{ time }}, arg = "time")
  c_col <- select_one(.data, {{ catch }}, arg = "catch")
  i_col <- select_one(.data, {{ index }}, arg = "index")
  by <- select_by(.data, {{ .by }})
  model <- rlang::arg_match(model)
  check_positive_number(shape)
  sp <- split_rows(.data, by)
  rows <- list()
  augs <- list()
  for (g in seq_along(sp$rows)) {
    d <- .data[sp$rows[[g]], , drop = FALSE]
    d <- d[order(d[[t_col]]), , drop = FALSE]
    catch_v <- check_numeric_col(d, c_col, "catch")
    idx <- check_numeric_col(d, i_col, "index")
    if (anyNA(catch_v) || any(catch_v < 0)) cli::cli_abort("Catches must be complete and >= 0.")
    ok <- !is.na(idx) & idx > 0
    if (sum(ok) < 5L) cli::cli_abort("At least five positive index values are needed.")
    est_b1 <- is.null(b1_ratio)
    conc <- function(z) {
      r <- exp(z[1])
      k <- exp(z[2])
      b1 <- if (est_b1) expit(z[3]) * k else b1_ratio * k
      b <- sp_project(model, r, k, b1, catch_v, shape)
      lq <- mean(log(idx[ok]) - log(b[ok]))
      res <- log(idx[ok]) - lq - log(b[ok])
      list(b = b, q = exp(lq), sigma = sqrt(mean(res^2)), res = res)
    }
    nll <- function(z) {
      cc <- conc(z)
      v <- sum(ok) / 2 * (log(2 * pi * cc$sigma^2) + 1)
      if (is.finite(v)) v else 1e10
    }
    k0 <- log(max(catch_v) * 10 + sum(catch_v))
    grid <- expand.grid(lr = log(c(0.1, 0.3, 0.6, 1)), lk = k0 + log(c(0.5, 1, 2, 4)))
    if (est_b1) grid$b <- 1
    vals <- apply(grid, 1, nll)
    st <- as.numeric(grid[which.min(vals), ])
    opt <- stats::optim(st, nll, control = list(maxit = 5000, reltol = 1e-12))
    opt <- stats::optim(opt$par, nll, method = "BFGS", control = list(maxit = 2000))
    cc <- conc(opt$par)
    r <- exp(opt$par[1])
    k <- exp(opt$par[2])
    ref <- sp_reference(model, r, k, shape)
    n <- length(catch_v)
    f <- catch_v / cc$b
    npar <- length(opt$par) + 2L
    rows[[g]] <- tibble::tibble(
      model = model, r = r, K = k, q = cc$q,
      b1_ratio = if (est_b1) expit(opt$par[3]) else b1_ratio, sigma = cc$sigma,
      msy = ref[["msy"]], b_msy = ref[["b_msy"]], f_msy = ref[["f_msy"]],
      b_status = cc$b[n] / ref[["b_msy"]], f_status = f[n] / ref[["f_msy"]],
      loglik = -opt$value, aic = 2 * opt$value + 2 * npar
    )
    fitted <- cc$q * cc$b
    augs[[g]] <- tibble::tibble(
      time = d[[t_col]], catch = catch_v, index = idx, biomass = cc$b, .fitted = fitted,
      .resid = log(idx) - log(fitted), b_ratio = cc$b / ref[["b_msy"]],
      f_ratio = f / ref[["f_msy"]]
    )
  }
  out <- bind_key(sp$key, rows)
  new_pop_result(out, "surplus_production",
                 meta = list(augment = bind_key(sp$key, augs), by = by),
                 required = c(by, "msy"))
}

#' Simulate harvest strategies
#'
#' `pop_harvest_sim()` compares harvest strategies on a stochastic growth
#' model: a constant quota (a fixed catch each year), constant effort (a
#' fixed fraction of the stock) and constant escapement (harvest
#' everything above a target stock size). Growth follows a model from
#' [pop_growth_fit()] with log-normal environmental noise; the harvest is
#' taken after growth each year.
#'
#' @param model,r,K,theta Growth model and parameters.
#' @param strategy `"constant_quota"`, `"constant_effort"` or
#'   `"constant_escapement"`.
#' @param level The quota (catch per year), the harvest fraction (between
#'   0 and 1) or the escapement target, depending on `strategy`.
#' @param n0 Starting stock size. Defaults to `K`.
#' @param years Number of years.
#' @param sigma Standard deviation of log-normal environmental noise.
#' @param nsim Number of replicate simulations.
#'
#' @return A tibble with columns `sim`, `time`, `n` (stock after harvest)
#'   and `harvest`.
#' @references Lande, R., Engen, S. and Saether, B.-E. (1995). Optimal
#'   harvesting of fluctuating populations with a risk of extinction.
#'   *American Naturalist*, 145, 728-745. \doi{10.1086/285765}
#' @family harvesting
#' @export
#' @examples
#' set.seed(3)
#' quota <- pop_harvest_sim("logistic", r = 0.5, K = 1000, strategy = "constant_quota",
#'                          level = 110, years = 50, sigma = 0.2, nsim = 50)
#' escape <- pop_harvest_sim("logistic", r = 0.5, K = 1000, strategy = "constant_escapement",
#'                           level = 500, years = 50, sigma = 0.2, nsim = 50)
#' c(quota = mean(quota$n[quota$time == 50] < 1), escapement = mean(escape$n[escape$time == 50] < 1))
pop_harvest_sim <- function(model = "logistic", r = 0.5, K = 1000, theta = 1,
                            strategy = c("constant_quota", "constant_effort",
                                         "constant_escapement"),
                            level, n0 = K, years = 50, sigma = 0, nsim = 100) {
  model <- rlang::arg_match(model, setdiff(growth_models, "exponential"))
  strategy <- rlang::arg_match(strategy)
  check_positive_number(level, allow_zero = TRUE)
  if (strategy == "constant_effort") check_probability(level)
  check_whole_number(years)
  check_whole_number(nsim)
  check_positive_number(sigma, allow_zero = TRUE)
  par <- c(r = r, K = K, theta = theta)
  sims <- lapply(seq_len(nsim), function(s) {
    n <- numeric(years + 1L)
    h <- numeric(years + 1L)
    n[1] <- n0
    for (t in seq_len(years)) {
      grown <- if (n[t] > 0) {
        n[t] * exp(growth_rate_fun(model, par, n[t]) + stats::rnorm(1, 0, sigma))
      } else {
        0
      }
      take <- switch(strategy,
        constant_quota = min(level, grown),
        constant_effort = level * grown,
        constant_escapement = max(grown - level, 0)
      )
      h[t + 1L] <- take
      n[t + 1L] <- grown - take
      if (n[t + 1L] < 1) n[t + 1L] <- 0
    }
    tibble::tibble(sim = s, time = 0:years, n = n, harvest = h)
  })
  vctrs::vec_rbind(!!!sims)
}
