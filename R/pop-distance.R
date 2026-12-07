# Conventional distance sampling for line and point transects.

detect_fun <- function(key, x, par) {
  switch(key,
    half_normal = exp(-x^2 / (2 * exp(par[1])^2)),
    hazard_rate = 1 - exp(-(pmax(x, 1e-12) / exp(par[1]))^(-exp(par[2])))
  )
}

# Integral of g (lines) or 2 pi r g (points) from 0 to w.
detect_integral <- function(key, par, w, transect) {
  f <- if (transect == "line") {
    function(x) detect_fun(key, x, par)
  } else {
    function(x) 2 * pi * x * detect_fun(key, x, par)
  }
  stats::integrate(f, 0, w, rel.tol = 1e-10, subdivisions = 500L)$value
}

fit_distance_key <- function(key, x, w, transect) {
  nll <- function(par) {
    mu <- detect_integral(key, par, w, transect)
    g <- detect_fun(key, x, par)
    dens <- if (transect == "line") g / mu else 2 * pi * x * g / mu
    v <- -sum(log(pmax(dens, 1e-300)))
    if (is.finite(v)) v else 1e10
  }
  if (key == "half_normal") {
    opt <- stats::optimize(nll, log(c(w / 1000, w * 100)), tol = 1e-10)
    best <- list(par = opt$minimum, value = opt$objective)
  } else {
    s0 <- log(max(stats::sd(x), w / 100))
    starts <- list(c(s0, log(2)), c(s0 - 0.5, log(3)), c(s0 + 0.3, log(1.5)))
    opts <- lapply(starts, function(st) {
      tryCatch(stats::optim(st, nll, control = list(maxit = 2000, reltol = 1e-12)),
               error = function(e) NULL)
    })
    opts <- Filter(Negate(is.null), opts)
    best <- opts[[which.min(vapply(opts, `[[`, numeric(1), "value"))]]
    refined <- tryCatch(stats::optim(best$par, nll, method = "BFGS",
                                     control = list(maxit = 2000, reltol = 1e-12)),
                        error = function(e) best)
    if (refined$value <= best$value) best <- refined
  }
  vc <- hessian_vcov(num_hessian(nll, best$par))
  mu <- detect_integral(key, best$par, w, transect)
  grad <- vapply(seq_along(best$par), function(j) {
    h <- 1e-5 * max(abs(best$par[j]), 1)
    e <- numeric(length(best$par))
    e[j] <- h
    (detect_integral(key, best$par + e, w, transect) -
        detect_integral(key, best$par - e, w, transect)) / (2 * h)
  }, numeric(1))
  var_mu <- as.numeric(t(grad) %*% vc %*% grad)
  list(key = key, par = best$par, vcov = vc, mu = mu, var_mu = var_mu,
       loglik = -best$value, k = length(best$par))
}

#' Distance sampling density estimation
#'
#' `pop_distance()` fits a detection function to perpendicular distances
#' (line transects) or radial distances (point transects) by maximum
#' likelihood and estimates density (Buckland et al., 2001). The keys are
#' the half-normal, \eqn{g(x) = \exp(-x^2 / 2\sigma^2)}, and the hazard
#' rate, \eqn{g(x) = 1 - \exp[-(x/\sigma)^{-b}]}. With line length (or
#' number of points) \eqn{L} and \eqn{n} detections within truncation
#' distance \eqn{w},
#' \deqn{\hat D = \frac{n}{2 L \hat\mu} \;\; \textrm{(lines)}, \qquad
#'   \hat D = \frac{n}{L \hat\nu} \;\; \textrm{(points)}}
#' where \eqn{\mu = \int_0^w g(x)\,dx} is the effective strip half-width and
#' \eqn{\nu = 2\pi\int_0^w r g(r)\,dr} the effective area per point. The
#' variance combines the detection function (delta method) and the
#' encounter rate, which is assumed Poisson.
#'
#' @param .data A data frame with one row per detection.
#' @param distance <[`tidy-select`][dplyr::dplyr_tidy_select]> Column of
#'   distances.
#' @param effort Total line length or number of points, in units that
#'   match `distance`.
#' @param transect `"line"` or `"point"`.
#' @param key One or both of `"half_normal"` and `"hazard_rate"`.
#' @param truncation Truncation distance \eqn{w}. `NULL` uses the largest
#'   distance.
#' @param area Optional area of the study region, to give abundance.
#' @param level Confidence level (log-normal intervals).
#'
#' @return A `<pop_result>` with one row per key and columns `key`, `n`,
#'   `esw` (effective strip half-width, lines) or `eda` (effective
#'   detection area per point, points), `p_detect` (average detection
#'   probability within \eqn{w}), `density`, `std.error`, `conf.low`,
#'   `conf.high`, `abundance` (when `area` is given), `aic` and
#'   `delta_aic`. `autoplot()` shows the fitted detection function over
#'   the distance histogram.
#' @references Buckland, S. T., Anderson, D. R., Burnham, K. P., Laake, J.
#'   L., Borchers, D. L. and Thomas, L. (2001). *Introduction to Distance
#'   Sampling*. Oxford University Press, Oxford.
#' @family distance sampling
#' @export
#' @examples
#' pop_distance(line_transects, distance, effort = 50, truncation = 40,
#'              key = c("half_normal", "hazard_rate"))
pop_distance <- function(.data, distance, effort, transect = c("line", "point"),
                         key = "half_normal", truncation = NULL, area = NULL,
                         level = 0.95) {
  check_data_frame(.data)
  col <- select_one(.data, {{ distance }}, arg = "distance")
  x <- check_numeric_col(.data, col, "distance")
  transect <- rlang::arg_match(transect)
  key <- unique(rlang::arg_match(key, c("half_normal", "hazard_rate"), multiple = TRUE))
  check_positive_number(effort)
  check_level(level)
  x <- x[!is.na(x)]
  if (any(x < 0)) cli::cli_abort("Distances must be non-negative.")
  w <- truncation %||% max(x)
  check_positive_number(w, arg = "truncation")
  x <- x[x <= w]
  n <- length(x)
  if (n < 10L) cli::cli_abort("At least 10 detections within the truncation distance are needed.")
  fits <- lapply(key, fit_distance_key, x = x, w = w, transect = transect)
  rows <- lapply(fits, function(f) {
    dens <- if (transect == "line") n / (2 * effort * f$mu) else n / (effort * f$mu)
    cv2 <- 1 / n + f$var_mu / f$mu^2
    se <- dens * sqrt(cv2)
    cc <- exp(z_quantile(level) * sqrt(log(1 + cv2)))
    pa <- if (transect == "line") f$mu / w else f$mu / (pi * w^2)
    out <- tibble::tibble(key = f$key, n = n, esw = NA_real_, eda = NA_real_,
                          p_detect = pa, density = dens, std.error = se,
                          conf.low = dens / cc, conf.high = dens * cc,
                          abundance = if (is.null(area)) NA_real_ else dens * area,
                          aic = -2 * f$loglik + 2 * f$k)
    if (transect == "line") out$esw <- f$mu else out$eda <- f$mu
    out
  })
  out <- vctrs::vec_rbind(!!!rows)
  out$delta_aic <- out$aic - min(out$aic)
  if (transect == "line") out$eda <- NULL else out$esw <- NULL
  new_pop_result(out, "distance",
                 meta = list(fits = fits, x = x, w = w, transect = transect),
                 required = c("key", "density"))
}
