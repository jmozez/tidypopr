#' Count-based population viability analysis
#'
#' Estimates the risk that a population falls below a quasi-extinction
#' threshold, from a time series of counts, with the diffusion
#' approximation (Dennis et al. 1991; Morris and Doak 2002). The mean
#' `mu` and variance `sigma2` of the yearly log growth rate are estimated
#' by regression of \eqn{\log(N_{t+\tau}/N_t)/\sqrt{\tau}} on
#' \eqn{\sqrt{\tau}} through the origin, so the intervals between counts
#' may differ. The probability of reaching the threshold by each time is
#' the inverse Gaussian distribution function, with confidence limits from
#' a parametric bootstrap of `mu` (normal) and `sigma2` (chi-squared).
#'
#' @param data A data frame with one row per count.
#' @param time,count Columns with the time (e.g. year) and the count.
#' @param threshold The quasi-extinction threshold (a number of individuals).
#' @param horizon How far ahead to compute the risk, in time units.
#' @param start The current size; default the last count.
#' @param nboot Bootstrap replicates for the confidence limits (0 for none).
#' @param level Confidence level.
#' @param seed Optional random seed for the bootstrap.
#' @return A `pop_pva` tibble with `time` and the cumulative probability
#'   of quasi-extinction `prob` with `conf.low` and `conf.high`. [glance()]
#'   gives `mu`, `sigma2` and their confidence limits, the number of counts
#'   and the probability by the horizon.
#' @references
#' Dennis B, Munholland PL, Scott JM (1991). Estimation of growth and
#' extinction parameters for endangered species. *Ecological Monographs*
#' 61, 115-143. \doi{10.2307/1943004}
#'
#' Morris WF, Doak DF (2002). *Quantitative Conservation Biology: Theory
#' and Practice of Population Viability Analysis*. Sinauer, Sunderland.
#' @examples
#' risk <- pop_pva(grizzly, year, count, threshold = 20, horizon = 100, seed = 1)
#' glance(risk)
#' autoplot(risk)
#' @export
pop_pva <- function(data, time, count, threshold, horizon = 50, start = NULL, nboot = 1000,
                    level = 0.95, seed = NULL) {
  check_df(data)
  check_prob(level, "level")
  tcol <- pop_col(data, rlang::enquo(time), "time")
  ycol <- pop_col(data, rlang::enquo(count), "count")
  d <- data[order(data[[tcol]]), c(tcol, ycol)]
  d <- d[stats::complete.cases(d), ]
  tt <- as.numeric(d[[tcol]])
  y <- d[[ycol]]
  if (length(y) < 5) cli::cli_abort("Use at least 5 counts.", call = NULL)
  if (any(y <= 0)) cli::cli_abort("Counts must be positive: the log growth rate is undefined at zero.", call = NULL)
  tau <- diff(tt)
  xr <- sqrt(tau)
  yr <- diff(log(y)) / xr
  fit <- stats::lm(yr ~ 0 + xr)
  mu <- unname(stats::coef(fit))
  q <- length(yr)
  s2 <- sum(stats::residuals(fit)^2) / (q - 1)
  start <- start %||% y[length(y)]
  if (!(threshold > 0 && threshold < start)) {
    cli::cli_abort("{.arg threshold} must be positive and below the current size ({start}).", call = NULL)
  }
  dd <- log(start / threshold)
  grid <- seq(0, horizon, length.out = 201)[-1]
  p <- pva_cdf(grid, mu, s2, dd)
  alpha <- 1 - level
  lo <- hi <- rep(NA_real_, length(grid))
  if (nboot > 0) {
    if (!is.null(seed)) {
      old <- if (exists(".Random.seed", globalenv())) get(".Random.seed", globalenv()) else NULL
      on.exit(if (!is.null(old)) assign(".Random.seed", old, globalenv()), add = TRUE)
      set.seed(seed)
    }
    mus <- stats::rnorm(nboot, mu, sqrt(s2 / sum(tau)))
    s2s <- s2 * stats::rchisq(nboot, q - 1) / (q - 1)
    sims <- vapply(seq_len(nboot), function(b) pva_cdf(grid, mus[b], s2s[b], dd), numeric(length(grid)))
    lo <- apply(sims, 1, stats::quantile, alpha / 2, names = FALSE)
    hi <- apply(sims, 1, stats::quantile, 1 - alpha / 2, names = FALSE)
  }
  tq <- stats::qt(1 - alpha / 2, q - 1)
  summ <- tibble::tibble(
    mu = mu, mu_low = mu - tq * sqrt(s2 / sum(tau)), mu_high = mu + tq * sqrt(s2 / sum(tau)),
    sigma2 = s2, sigma2_low = (q - 1) * s2 / stats::qchisq(1 - alpha / 2, q - 1),
    sigma2_high = (q - 1) * s2 / stats::qchisq(alpha / 2, q - 1),
    lambda_geometric = exp(mu), counts = length(y), start = start, threshold = threshold,
    horizon = horizon, prob_horizon = p[length(p)], prob_ultimate = if (mu < 0) 1 else exp(-2 * mu * dd / s2)
  )
  new_pop_tbl(tibble::tibble(time = grid, prob = p, conf.low = lo, conf.high = hi), "pop_pva", summary = summ)
}

pva_cdf <- function(t, mu, s2, d) {
  st <- sqrt(s2 * t)
  g <- stats::pnorm((-d - mu * t) / st)
  e <- -2 * mu * d / s2
  g + if (e > 700) 0 else exp(e) * stats::pnorm((-d + mu * t) / st)
}

#' @export
glance.pop_pva <- function(x, ...) attr(x, "summary")

#' @export
autoplot.pop_pva <- function(object, ...) {
  g <- glance(object)
  p <- ggplot2::ggplot(tidy(object), ggplot2::aes(.data$time, .data$prob))
  if (!all(is.na(object$conf.low))) {
    p <- p + ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$conf.low, ymax = .data$conf.high),
      fill = "#56B4E9", alpha = 0.3
    )
  }
  p + ggplot2::geom_line(colour = "#0072B2", linewidth = 1) +
    ggplot2::coord_cartesian(ylim = c(0, 1)) +
    ggplot2::labs(x = "Years from now", y = "Probability of quasi-extinction",
      subtitle = sprintf("Threshold %s individuals, from %s now", format(g$threshold), format(g$start))) +
    ggplot2::theme_minimal(base_size = 11)
}
