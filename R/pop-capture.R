#' Abundance from a two-sample mark-recapture study
#'
#' Chapman's (1951) nearly unbiased form of the Lincoln-Petersen estimator,
#' with Seber's (1970) variance and a normal-theory interval.
#'
#' @param marked Animals marked and released in the first sample.
#' @param caught Animals caught in the second sample.
#' @param recaptured Marked animals among those caught in the second sample.
#' @param level Confidence level.
#' @return A tibble with the estimate `N`, its standard error and
#'   confidence limits. Several studies can be given as vectors.
#' @references
#' Chapman DG (1951). Some properties of the hypergeometric distribution
#' with applications to zoological sample censuses. *University of
#' California Publications in Statistics* 1, 131-160.
#'
#' Seber GAF (1970). The effects of trap response on tag recapture
#' estimates. *Biometrics* 26, 13-22. \doi{10.2307/2529040}
#' @examples
#' pop_lincoln(marked = 200, caught = 150, recaptured = 30)
#' @export
pop_lincoln <- function(marked, caught, recaptured, level = 0.95) {
  check_prob(level, "level")
  if (any(recaptured > pmin(marked, caught)) || any(c(marked, caught, recaptured) < 0)) {
    cli::cli_abort(
      "{.arg recaptured} cannot exceed {.arg marked} or {.arg caught}, and counts must be non-negative.",
      call = NULL
    )
  }
  n <- (marked + 1) * (caught + 1) / (recaptured + 1) - 1
  v <- (marked + 1) * (caught + 1) * (marked - recaptured) * (caught - recaptured) /
    ((recaptured + 1)^2 * (recaptured + 2))
  z <- z_level(level)
  tibble::tibble(
    marked = marked, caught = caught, recaptured = recaptured, N = n, std.error = sqrt(v),
    conf.low = pmax(n - z * sqrt(v), marked + caught - recaptured), conf.high = n + z * sqrt(v)
  )
}

#' Survival from capture histories: Cormack-Jolly-Seber models
#'
#' Fits Cormack-Jolly-Seber models (Lebreton et al. 1992) by maximum
#' likelihood to the capture histories of marked animals: apparent
#' survival `phi` between occasions and recapture probability `p` at each
#' occasion, either constant or varying with time. In the full time model
#' the last survival and recapture probabilities cannot be separated; only
#' their product is estimable, and it is reported as `phi x p`.
#'
#' @param data A data frame with one row per animal and a column of
#'   capture histories ("1001..."), or one row per capture with an animal
#'   identifier and an occasion number.
#' @param history Column with capture histories (first form).
#' @param id,occasion Columns with animal and occasion (second form).
#' @param model `"constant"` (`phi(.) p(.)`), `"time"` (`phi(t) p(t)`),
#'   `"phi_time"` (`phi(t) p(.)`) or `"p_time"` (`phi(.) p(t)`), or several
#'   to compare.
#' @param level Confidence level (intervals on the logit scale).
#' @return A `pop_cjs` tibble with one row per model and parameter:
#'   `parameter`, `interval` (the occasion or interval it applies to),
#'   `estimate`, `std.error`, `conf.low` and `conf.high`. [glance()] gives
#'   the log-likelihood, number of parameters, AIC, AICc and delta AICc
#'   for each model.
#' @references Lebreton J-D, Burnham KP, Clobert J, Anderson DR (1992).
#'   Modeling survival and testing biological hypotheses using marked
#'   animals: a unified approach with case studies. *Ecological
#'   Monographs* 62, 67-118. \doi{10.2307/2937171}
#' @examples
#' cjs <- pop_cjs(dipper, history = ch, model = c("constant", "phi_time"))
#' glance(cjs)
#' cjs
#' @export
pop_cjs <- function(data, history = NULL, id = NULL, occasion = NULL,
                    model = "constant", level = 0.95) {
  check_df(data)
  check_prob(level, "level")
  model <- rlang::arg_match(model, c("constant", "time", "phi_time", "p_time"), multiple = TRUE)
  hq <- rlang::enquo(history)
  if (!rlang::quo_is_null(hq)) {
    ch <- as.character(data[[pop_col(data, hq, "history")]])
    if (any(!grepl("^[01]+$", ch)) || length(unique(nchar(ch))) != 1) {
      cli::cli_abort("Capture histories must be strings of 0 and 1 of equal length.", call = NULL)
    }
    h <- do.call(rbind, lapply(strsplit(ch, ""), as.integer))
  } else {
    ic <- pop_col(data, rlang::enquo(id), "id")
    oc <- pop_col(data, rlang::enquo(occasion), "occasion")
    occ <- sort(unique(data[[oc]]))
    ids <- unique(data[[ic]])
    h <- matrix(0L, length(ids), length(occ))
    h[cbind(match(data[[ic]], ids), match(data[[oc]], occ))] <- 1L
  }
  h <- h[rowSums(h) > 0, , drop = FALSE]
  k <- ncol(h)
  if (k < 3) cli::cli_abort("Use at least 3 capture occasions.", call = NULL)
  first <- apply(h, 1, function(r) which(r == 1)[1])
  last <- apply(h, 1, function(r) max(which(r == 1)))
  keep <- first < k
  h <- h[keep, , drop = FALSE]
  first <- first[keep]
  last <- last[keep]
  # Collapse identical histories for speed.
  key <- apply(h, 1, paste, collapse = "")
  freq <- as.vector(table(key)[unique(key)])
  u <- !duplicated(key)
  h <- h[u, , drop = FALSE]
  first <- first[u]
  last <- last[u]
  rows <- list()
  fits <- list()
  for (m in model) {
    f <- cjs_fit(h, first, last, freq, m, level)
    rows[[m]] <- dplyr::mutate(f$par, model = m, .before = 1)
    fits[[m]] <- tibble::tibble(model = m, loglik = f$loglik, n_par = f$npar,
      aic = -2 * f$loglik + 2 * f$npar,
      aicc = -2 * f$loglik + 2 * f$npar + 2 * f$npar * (f$npar + 1) / max(sum(freq) - f$npar - 1, 1),
      animals = sum(freq), occasions = k, converged = f$converged)
  }
  g <- dplyr::bind_rows(fits)
  g$delta_aicc <- g$aicc - min(g$aicc)
  new_pop_tbl(dplyr::bind_rows(rows), "pop_cjs", summary = g)
}

cjs_index <- function(m, k) {
  # Map parameter vector to phi[1..k-1], p[2..k].
  switch(m,
    constant = list(phi = rep(1, k - 1), p = rep(2, k - 1), n = 2),
    time = list(phi = seq_len(k - 1), p = c(k - 1 + seq_len(k - 2), 0), n = 2 * k - 3),
    phi_time = list(phi = seq_len(k - 1), p = rep(k, k - 1), n = k),
    p_time = list(phi = rep(1, k - 1), p = 1 + seq_len(k - 1), n = k)
  )
}

cjs_fit <- function(h, first, last, freq, m, level) {
  k <- ncol(h)
  ix <- cjs_index(m, k)
  nll <- function(b) {
    pr <- stats::plogis(b)
    phi <- pr[ix$phi]
    p <- ifelse(ix$p == 0, 1, pr[pmax(ix$p, 1)])
    # chi[t]: probability of never being seen after occasion t, alive at t.
    chi <- numeric(k)
    chi[k] <- 1
    for (t in (k - 1):1) chi[t] <- (1 - phi[t]) + phi[t] * (1 - p[t]) * chi[t + 1]
    ll <- 0
    for (i in seq_len(nrow(h))) {
      a <- first[i]
      b2 <- last[i]
      li <- 0
      if (b2 > a) {
        for (t in a:(b2 - 1)) {
          li <- li + log(phi[t]) + if (h[i, t + 1] == 1) log(p[t]) else log(1 - p[t])
        }
      }
      ll <- ll + freq[i] * (li + log(chi[b2]))
    }
    -ll
  }
  o <- stats::optim(rep(0.5, ix$n), nll,
    method = "BFGS",
    control = list(maxit = 1000, reltol = 1e-14, ndeps = rep(1e-6, ix$n))
  )
  o <- stats::optim(o$par, nll, method = "BFGS", control = list(maxit = 1000, reltol = 1e-16, ndeps = rep(1e-7, ix$n)))
  hs <- stats::optimHess(o$par, nll)
  vc <- tryCatch(solve(hs), error = function(e) MASS_ginv(hs))
  se <- sqrt(pmax(diag(vc), 0))
  z <- z_level(level)
  nm <- cjs_names(m, k)
  est <- stats::plogis(o$par)
  par <- tibble::tibble(
    parameter = nm$parameter, interval = nm$interval, estimate = est,
    std.error = se * est * (1 - est),
    conf.low = stats::plogis(o$par - z * se), conf.high = stats::plogis(o$par + z * se)
  )
  if (m == "time") {
    # The last phi and p share one parameter: their product.
    par$parameter[k - 1] <- "phi x p"
    par$interval[k - 1] <- sprintf("%d-%d", k - 1, k)
  }
  list(par = par, loglik = -o$value, npar = ix$n, converged = o$convergence == 0)
}

cjs_names <- function(m, k) {
  iv <- sprintf("%d-%d", seq_len(k - 1), seq_len(k - 1) + 1)
  switch(m,
    constant = list(parameter = c("phi", "p"), interval = c("all", "all")),
    time = list(parameter = c(rep("phi", k - 1), rep("p", k - 2)), interval = c(iv, as.character(2:(k - 1)))),
    phi_time = list(parameter = c(rep("phi", k - 1), "p"), interval = c(iv, "all")),
    p_time = list(parameter = c("phi", rep("p", k - 1)), interval = c("all", as.character(2:k)))
  )
}

MASS_ginv <- function(x) {
  s <- svd(x)
  d <- ifelse(s$d > max(s$d) * 1e-10, 1 / s$d, 0)
  s$v %*% (d * t(s$u))
}

#' @export
glance.pop_cjs <- function(x, ...) attr(x, "summary")

#' @export
autoplot.pop_cjs <- function(object, ...) {
  d <- tidy(object)
  ggplot2::ggplot(d, ggplot2::aes(.data$interval, .data$estimate, colour = .data$model)) +
    ggplot2::geom_pointrange(ggplot2::aes(ymin = .data$conf.low, ymax = .data$conf.high),
      position = ggplot2::position_dodge(width = 0.5)) +
    ggplot2::facet_wrap(ggplot2::vars(.data$parameter), scales = "free_x") +
    ggplot2::coord_cartesian(ylim = c(0, 1)) +
    ggplot2::labs(x = "Interval or occasion", y = "Estimate", colour = "Model") +
    ggplot2::theme_minimal(base_size = 11)
}
