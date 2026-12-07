# Capture-mark-recapture: closed population abundance and open population
# survival and recruitment.

# Log-normal interval for N with a known minimum (Chao, 1987).
chao_ci <- function(est, v, seen, level) {
  f0 <- pmax(est - seen, 1e-8)
  cc <- exp(z_quantile(level) * sqrt(log(1 + v / f0^2)))
  list(low = seen + f0 / cc, high = seen + f0 * cc)
}

#' Multiple-census (Schnabel) abundance estimates
#'
#' `pop_schnabel()` estimates closed population size from a series of
#' samples in which every unmarked capture is marked and released. It
#' returns Chapman's version of the Schnabel estimator,
#' \eqn{\hat N = \sum_t C_t M_t / (\sum_t R_t + 1)}, with a Poisson
#' interval, and the Schumacher-Eschmeyer regression estimator,
#' \eqn{\hat N = \sum_t C_t M_t^2 / \sum_t R_t M_t}, with a \eqn{t}
#' interval on \eqn{1/N}.
#'
#' @param .data A data frame with one row per sample, in time order.
#' @param caught,recaptured <[`tidy-select`][dplyr::dplyr_tidy_select]>
#'   Columns with the total catch \eqn{C_t} and the number of marked
#'   animals in the catch \eqn{R_t}.
#' @param marked <[`tidy-select`][dplyr::dplyr_tidy_select]> Optional
#'   column with the number of marked animals at large before each sample,
#'   \eqn{M_t}. By default it is the cumulative number of new marks
#'   released in earlier samples.
#' @param level Confidence level.
#' @param .by <[`tidy-select`][dplyr::dplyr_tidy_select]> Optional columns
#'   identifying separate studies.
#'
#' @return A `<pop_result>` with two rows per study (`method` is
#'   `"schnabel"` or `"schumacher_eschmeyer"`) and columns `N`,
#'   `conf.low`, `conf.high` and `samples`.
#' @references Schnabel, Z. E. (1938). The estimation of the total fish
#'   population of a lake. *American Mathematical Monthly*, 45, 348-352.
#'   \doi{10.1080/00029890.1938.11990818}
#'
#'   Krebs, C. J. (1999). *Ecological Methodology*. 2nd edition. Addison
#'   Wesley Longman, Menlo Park.
#' @family capture-recapture
#' @export
#' @examples
#' # An illustrative multiple-census study
#' sunfish <- tibble::tibble(
#'   caught = c(10, 27, 17, 7, 1, 5, 6, 15, 9, 18, 16, 5, 7, 19),
#'   recaptured = c(0, 0, 0, 0, 0, 1, 2, 1, 5, 5, 4, 2, 2, 3)
#' )
#' pop_schnabel(sunfish, caught, recaptured)
pop_schnabel <- function(.data, caught, recaptured, marked = NULL, level = 0.95, .by = NULL) {
  check_data_frame(.data)
  c_col <- select_one(.data, {{ caught }}, arg = "caught")
  r_col <- select_one(.data, {{ recaptured }}, arg = "recaptured")
  m_col <- select_optional(.data, {{ marked }}, arg = "marked")
  by <- select_by(.data, {{ .by }})
  check_level(level)
  out <- by_group(.data, by, function(d) {
    ct <- check_numeric_col(d, c_col, "caught")
    rt <- check_numeric_col(d, r_col, "recaptured")
    if (any(rt > ct)) cli::cli_abort("{.arg recaptured} cannot exceed {.arg caught}.")
    mt <- if (is.null(m_col)) c(0, cumsum(ct - rt))[seq_along(ct)] else d[[m_col]]
    s <- length(ct)
    sum_r <- sum(rt)
    n_s <- sum(ct * mt) / (sum_r + 1)
    alpha <- 1 - level
    pois <- c(stats::qchisq(alpha / 2, 2 * sum_r) / 2, stats::qchisq(1 - alpha / 2,
                                                                      2 * (sum_r + 1)) / 2)
    ci_s <- sum(ct * mt) / (rev(pois) + 1)
    use <- mt > 0
    scm2 <- sum(ct[use] * mt[use]^2)
    srm <- sum(rt[use] * mt[use])
    n_se <- scm2 / srm
    k <- sum(use)
    if (k > 2L && srm > 0) {
      var_inv <- (sum(rt[use]^2 / ct[use]) - srm^2 / scm2) / (k - 2) / scm2
      tq <- stats::qt(1 - alpha / 2, k - 2)
      inv <- 1 / n_se + c(1, -1) * tq * sqrt(max(var_inv, 0))
      ci_se <- 1 / inv
      ci_se[inv <= 0] <- Inf
    } else {
      ci_se <- c(NA_real_, NA_real_)
    }
    tibble::tibble(
      method = c("schnabel", "schumacher_eschmeyer"), N = c(n_s, n_se),
      conf.low = c(ci_s[1], ci_se[1]), conf.high = c(ci_s[2], ci_se[2]), samples = s
    )
  })
  new_pop_result(out, "schnabel", meta = list(by = by), required = c("method", "N"))
}

# ---- closed population models -----------------------------------------------

closed_models <- c("M0", "Mt", "Mb", "Mh2")

closed_loglik <- function(model, z, m, freq) {
  occ <- ncol(m)
  mt1 <- sum(freq)
  n_hat <- mt1 + exp(z[1])
  k <- rowSums(m)
  base <- lgamma(n_hat + 1) - lgamma(n_hat - mt1 + 1)
  switch(model,
    M0 = {
      p <- expit(z[2])
      base + sum(freq * (k * log(p) + (occ - k) * log1p(-p))) + (n_hat - mt1) * occ * log1p(-p)
    },
    Mt = {
      p <- expit(z[1 + seq_len(occ)])
      lp <- m %*% log(p) + (1 - m) %*% log1p(-p)
      base + sum(freq * lp) + (n_hat - mt1) * sum(log1p(-p))
    },
    Mb = {
      p <- expit(z[2])
      cc <- expit(z[3])
      first <- max.col(m, ties.method = "first")
      after <- occ - first
      recap <- k - 1
      lp <- (first - 1) * log1p(-p) + log(p) + recap * log(cc) + (after - recap) * log1p(-cc)
      base + sum(freq * lp) + (n_hat - mt1) * occ * log1p(-p)
    },
    Mh2 = {
      p1 <- expit(z[2])
      p2 <- expit(z[2] + exp(z[3]))
      w <- expit(z[4])
      lik <- w * p1^k * (1 - p1)^(occ - k) + (1 - w) * p2^k * (1 - p2)^(occ - k)
      p0 <- w * (1 - p1)^occ + (1 - w) * (1 - p2)^occ
      base + sum(freq * log(lik)) + (n_hat - mt1) * log(p0)
    }
  )
}

closed_start <- function(model, m, freq) {
  occ <- ncol(m)
  pbar <- min(max(sum(freq * rowSums(m)) / (sum(freq) * occ), 0.05), 0.9)
  f0 <- log(max(sum(freq) * 0.2, 1))
  switch(model,
    M0 = c(f0, logit(pbar)),
    Mt = c(f0, rep(logit(pbar), occ)),
    Mb = c(f0, logit(pbar), logit(pbar)),
    Mh2 = c(f0, logit(pbar / 2), log(1), 0)
  )
}

fit_closed <- function(model, m, freq, level) {
  nll <- function(z) {
    v <- -closed_loglik(model, z, m, freq)
    if (is.finite(v)) v else 1e10
  }
  st <- closed_start(model, m, freq)
  opt <- stats::optim(st, nll, method = "BFGS", control = list(maxit = 5000, reltol = 1e-12))
  opt2 <- stats::optim(opt$par, nll, method = "Nelder-Mead",
                       control = list(maxit = 5000, reltol = 1e-12))
  if (opt2$value < opt$value) opt <- opt2
  hess <- num_hessian(nll, opt$par)
  vc <- hessian_vcov(hess)
  mt1 <- sum(freq)
  f0 <- exp(opt$par[1])
  var_n <- f0^2 * vc[1, 1]
  ci <- chao_ci(mt1 + f0, var_n, mt1, level)
  k <- length(opt$par)
  n_eff <- mt1
  probs <- switch(model,
    M0 = c(p = expit(opt$par[2])),
    Mt = stats::setNames(expit(opt$par[-1]), paste0("p", seq_len(ncol(m)))),
    Mb = c(p = expit(opt$par[2]), c = expit(opt$par[3])),
    Mh2 = c(p1 = expit(opt$par[2]), p2 = expit(opt$par[2] + exp(opt$par[3])),
            pi1 = expit(opt$par[4]))
  )
  list(
    row = tibble::tibble(
      model = model, N = mt1 + f0, std.error = sqrt(var_n), conf.low = ci$low,
      conf.high = ci$high, n_seen = mt1, n_par = k, loglik = -opt$value,
      aicc = 2 * opt$value + 2 * k + 2 * k * (k + 1) / max(n_eff - k - 1, 1)
    ),
    probs = probs
  )
}

#' Closed population capture-recapture models
#'
#' `pop_closed()` estimates population size from capture histories of a
#' closed population with the full likelihood models of Otis et al. (1978):
#' `"M0"` (constant capture probability), `"Mt"` (capture probability
#' varies by occasion), `"Mb"` (a behavioural response, with different
#' first capture and recapture probabilities) and `"Mh2"` (individual
#' heterogeneity as a two-class finite mixture; Pledger, 2000). Models are
#' ranked by AICc. Intervals for \eqn{N} are log-normal (Chao, 1987).
#'
#' @param x A [pop_capture()].
#' @param model One or more of `"M0"`, `"Mt"`, `"Mb"` and `"Mh2"`.
#' @param level Confidence level.
#'
#' @return A `<pop_result>` with one row per model and columns `model`,
#'   `N`, `std.error`, `conf.low`, `conf.high`, `n_seen`, `n_par`,
#'   `loglik`, `aicc` and `delta_aicc`. [tidy()][tidy.pop_result] gives
#'   the capture probabilities.
#' @references Otis, D. L., Burnham, K. P., White, G. C. and Anderson, D. R.
#'   (1978). Statistical inference from capture data on closed animal
#'   populations. *Wildlife Monographs*, 62, 3-135.
#'
#'   Pledger, S. (2000). Unified maximum likelihood estimates for closed
#'   capture-recapture models using mixtures. *Biometrics*, 56, 434-442.
#'   \doi{10.1111/j.0006-341X.2000.00434.x}
#'
#'   Chao, A. (1987). Estimating the population size for capture-recapture
#'   data with unequal catchability. *Biometrics*, 43, 783-791.
#'   \doi{10.2307/2531532}
#' @family capture-recapture
#' @export
#' @examples
#' hares <- pop_capture(snowshoe_hares, ch)
#' pop_closed(hares, model = c("M0", "Mt", "Mb", "Mh2"))
pop_closed <- function(x, model = c("M0", "Mt", "Mb", "Mh2"), level = 0.95) {
  check_capture(x)
  model <- unique(rlang::arg_match(model, closed_models, multiple = TRUE))
  check_level(level)
  cm <- capture_matrix(x)
  if (ncol(cm$m) < 2L) cli::cli_abort("Closed models need at least two occasions.")
  fits <- lapply(model, fit_closed, m = cm$m, freq = cm$freq, level = level)
  out <- vctrs::vec_rbind(!!!lapply(fits, `[[`, "row"))
  out$delta_aicc <- out$aicc - min(out$aicc)
  probs <- vctrs::vec_rbind(!!!Map(function(f, md) {
    tibble::tibble(model = md, term = names(f$probs), estimate = unname(f$probs))
  }, fits, model))
  new_pop_result(out, "closed", meta = list(probs = probs), required = c("model", "N"))
}

# ---- Cormack-Jolly-Seber ----------------------------------------------------

cjs_design <- function(type, k) {
  if (type == "constant") rep(1L, k) else seq_len(k)
}

cjs_negll <- function(z, m, freq, first, last, phi_idx, p_idx) {
  occ <- ncol(m)
  n_phi <- max(phi_idx)
  phi <- expit(z[seq_len(n_phi)])[phi_idx]
  p <- expit(z[n_phi + seq_len(max(p_idx))])[p_idx]
  # chi[t]: probability of never being seen after occasion t.
  chi <- numeric(occ)
  chi[occ] <- 1
  for (t in (occ - 1L):1L) {
    chi[t] <- (1 - phi[t]) + phi[t] * (1 - p[t]) * chi[t + 1L]
  }
  ll <- 0
  for (i in seq_len(nrow(m))) {
    f <- first[i]
    l <- last[i]
    li <- 0
    if (l > f) {
      for (t in f:(l - 1L)) {
        y <- m[i, t + 1L]
        li <- li + log(phi[t]) + if (y == 1L) log(p[t]) else log1p(-p[t])
      }
    }
    ll <- ll + freq[i] * (li + log(chi[l]))
  }
  -ll
}

fit_cjs <- function(m, freq, phi_type, p_type, level) {
  occ <- ncol(m)
  first <- max.col(m, ties.method = "first")
  last <- occ + 1L - max.col(m[, occ:1, drop = FALSE], ties.method = "first")
  keep <- first < occ
  m <- m[keep, , drop = FALSE]
  freq <- freq[keep]
  first <- first[keep]
  last <- last[keep]
  if (nrow(m) == 0L) cli::cli_abort("No animals were released before the last occasion.")
  phi_idx <- cjs_design(phi_type, occ - 1L)
  p_idx <- cjs_design(p_type, occ - 1L)
  nz <- max(phi_idx) + max(p_idx)
  nll <- function(z) {
    v <- cjs_negll(z, m, freq, first, last, phi_idx, p_idx)
    if (is.finite(v)) v else 1e10
  }
  opt <- stats::optim(rep(0.5, nz), nll, method = "BFGS",
                      control = list(maxit = 5000, reltol = 1e-12))
  hess <- num_hessian(nll, opt$par)
  se <- hessian_se(hess)
  k <- nz - as.integer(phi_type == "time" && p_type == "time")
  n_eff <- sum(freq * (occ - first))
  z <- z_quantile(level)
  lab_phi <- if (phi_type == "constant") "phi" else paste0("phi", seq_len(occ - 1L))
  lab_p <- if (p_type == "constant") "p" else paste0("p", seq_len(occ - 1L) + 1L)
  est <- tibble::tibble(
    parameter = c(rep("phi", max(phi_idx)), rep("p", max(p_idx))),
    term = c(lab_phi, lab_p),
    estimate = expit(opt$par),
    std.error = expit(opt$par) * (1 - expit(opt$par)) * se,
    conf.low = expit(opt$par - z * se), conf.high = expit(opt$par + z * se)
  )
  list(est = est, loglik = -opt$value, k = k,
       aicc = 2 * opt$value + 2 * k + 2 * k * (k + 1) / max(n_eff - k - 1, 1),
       n_released = sum(freq))
}

# ---- Jolly-Seber ------------------------------------------------------------

js_estimates <- function(m, freq) {
  k <- ncol(m)
  w <- function(v) sum(freq * v)
  first <- max.col(m, ties.method = "first")
  n <- vapply(seq_len(k), function(t) w(m[, t]), numeric(1))
  marked_before <- vapply(seq_len(k), function(t) {
    if (t == 1L) rep(FALSE, nrow(m)) else first < t
  }, logical(nrow(m)))
  marked_before <- matrix(marked_before, nrow = nrow(m))
  later <- vapply(seq_len(k), function(t) {
    if (t == k) rep(0, nrow(m)) else as.numeric(rowSums(m[, (t + 1L):k, drop = FALSE]) > 0)
  }, numeric(nrow(m)))
  later <- matrix(later, nrow = nrow(m))
  mi <- vapply(seq_len(k), function(t) w(m[, t] * marked_before[, t]), numeric(1))
  big_r <- n
  ri <- vapply(seq_len(k), function(t) w(m[, t] * later[, t]), numeric(1))
  zi <- vapply(seq_len(k), function(t) {
    w((1 - m[, t]) * marked_before[, t] * later[, t])
  }, numeric(1))
  big_m <- mi + (big_r + 1) * zi / (ri + 1)
  big_m[1] <- 0
  big_m[k] <- NA
  big_n <- (n + 1) * big_m / (mi + 1)
  big_n[c(1, k)] <- NA
  phi <- c(big_m[-1] / (big_m[-k] - mi[-k] + big_r[-k]), NA)
  phi[k - 1L] <- NA
  births <- c(big_n[-1] - phi[-k] * (big_n[-k] - n[-k] + big_r[-k]), NA)
  p <- mi / big_m
  p[c(1, k)] <- NA
  tibble::tibble(occasion = seq_len(k), n = n, m = mi, r = ri, z = zi, M = big_m,
                 N = big_n, phi = phi, B = births, p = p)
}

#' Jolly-Seber abundance, survival and recruitment
#'
#' `pop_jolly_seber()` computes the classic Jolly-Seber estimates for an
#' open population (Jolly, 1965; Seber, 1965) with Seber's (1982)
#' small-sample adjustments: the marked population size \eqn{M_t},
#' abundance \eqn{N_t}, survival \eqn{\phi_t}, recruitment \eqn{B_t} and
#' capture probability \eqn{p_t}. Standard errors come from a
#' non-parametric bootstrap over individuals. All animals caught are
#' assumed to be released.
#'
#' @param x A [pop_capture()].
#' @param nboot Number of bootstrap resamples (0 for none).
#' @param level Confidence level for the percentile intervals.
#'
#' @return A `<pop_result>` with one row per occasion and columns
#'   `occasion`, `n`, `m`, `r`, `z`, `M`, `N`, `phi` (survival to the next
#'   occasion), `B` (recruits entering between this occasion and the
#'   next), `p`, and `N_low`, `N_high`, `phi_low` and `phi_high` from the
#'   bootstrap. Quantities that are not estimable are `NA`.
#' @references Jolly, G. M. (1965). Explicit estimates from capture-recapture
#'   data with both death and immigration-stochastic model. *Biometrika*,
#'   52, 225-247. \doi{10.2307/2333826}
#'
#'   Seber, G. A. F. (1982). *The Estimation of Animal Abundance and
#'   Related Parameters*. 2nd edition. Griffin, London.
#' @family capture-recapture
#' @export
#' @examples
#' set.seed(1)
#' pop_jolly_seber(pop_capture(dipper, ch), nboot = 50)
pop_jolly_seber <- function(x, nboot = 200, level = 0.95) {
  check_capture(x)
  check_whole_number(nboot, min = 0)
  check_level(level)
  cm <- capture_matrix(x)
  if (ncol(cm$m) < 4L) cli::cli_abort("Jolly-Seber estimates need at least four occasions.")
  out <- js_estimates(cm$m, cm$freq)
  if (nboot > 0L) {
    ind <- rep(seq_len(nrow(cm$m)), times = cm$freq)
    boots <- lapply(seq_len(nboot), function(b) {
      s <- tabulate(sample(ind, replace = TRUE), nbins = nrow(cm$m))
      e <- suppressWarnings(js_estimates(cm$m, s))
      cbind(e$N, e$phi)
    })
    alpha <- (1 - level) / 2
    q <- function(j, pr) {
      vals <- vapply(boots, function(b) b[, j], numeric(nrow(out)))
      vals <- matrix(vals, nrow = nrow(out))
      apply(vals, 1, function(v) {
        v <- v[is.finite(v)]
        if (length(v) < 2L) NA_real_ else stats::quantile(v, pr, names = FALSE)
      })
    }
    out$N_low <- q(1, alpha)
    out$N_high <- q(1, 1 - alpha)
    out$phi_low <- q(2, alpha)
    out$phi_high <- q(2, 1 - alpha)
  }
  new_pop_result(out, "jolly_seber", required = c("occasion", "N"))
}

# ---- robust design ----------------------------------------------------------

#' Pollock's robust design
#'
#' `pop_robust_design()` analyses capture histories collected under
#' Pollock's (1982) robust design: several closely spaced secondary
#' occasions (closed population) within each of several primary periods
#' (open population). Abundance in each primary period is estimated with
#' a closed population model ([pop_closed()]) and survival between primary
#' periods with a Cormack-Jolly-Seber model ([pop_cjs()]) on histories
#' collapsed to the primary periods. This "ad hoc" robust design allows
#' heterogeneity or behavioural effects in the closed models, which the
#' Jolly-Seber model cannot. Recruits are \eqn{B_t = N_{t+1} - \phi_t N_t}.
#'
#' @param x A [pop_capture()] in which each history has one character per
#'   secondary occasion.
#' @param primary An integer vector with the primary period of each
#'   secondary occasion, for example `rep(1:5, each = 3)`.
#' @param model The closed population model for each primary period.
#' @param phi,p Time structure of the CJS model between primary periods.
#' @param level Confidence level.
#'
#' @return A `<pop_result>` with one row per primary period and columns
#'   `primary`, `N`, `N_low`, `N_high`, `phi` (survival to the next
#'   primary period), `phi_low`, `phi_high` and `recruits`.
#' @references Pollock, K. H. (1982). A capture-recapture design robust to
#'   unequal probability of capture. *Journal of Wildlife Management*, 46,
#'   752-757. \doi{10.2307/3808568}
#' @family capture-recapture
#' @export
#' @examples
#' rd <- pop_capture(robust_sim, ch)
#' pop_robust_design(rd, primary = rep(1:5, each = 4))
pop_robust_design <- function(x, primary, model = "M0", phi = "time", p = "time",
                              level = 0.95) {
  check_capture(x)
  model <- rlang::arg_match(model, closed_models)
  cm <- capture_matrix(x)
  occ <- ncol(cm$m)
  if (length(primary) != occ || anyNA(primary)) {
    cli::cli_abort("{.arg primary} must have one entry per secondary occasion ({occ}).")
  }
  periods <- unique(primary)
  if (length(periods) < 3L) cli::cli_abort("The robust design needs at least three primary periods.")
  closed <- lapply(periods, function(j) {
    sub <- cm$m[, primary == j, drop = FALSE]
    keep <- rowSums(sub) > 0
    fit_closed(model, sub[keep, , drop = FALSE], cm$freq[keep], level)$row
  })
  closed <- vctrs::vec_rbind(!!!closed)
  collapsed <- vapply(periods, function(j) {
    as.integer(rowSums(cm$m[, primary == j, drop = FALSE]) > 0)
  }, integer(nrow(cm$m)))
  collapsed <- matrix(collapsed, nrow = nrow(cm$m))
  keep <- rowSums(collapsed) > 0
  cj <- fit_cjs(collapsed[keep, , drop = FALSE], cm$freq[keep], phi, p, level)
  phis <- cj$est[cj$est$parameter == "phi", , drop = FALSE]
  k <- length(periods)
  phi_v <- rep(phis$estimate, length.out = k - 1L)
  lo <- rep(phis$conf.low, length.out = k - 1L)
  hi <- rep(phis$conf.high, length.out = k - 1L)
  out <- tibble::tibble(
    primary = periods, N = closed$N, N_low = closed$conf.low, N_high = closed$conf.high,
    phi = c(phi_v, NA), phi_low = c(lo, NA), phi_high = c(hi, NA)
  )
  if (phi == "time" && p == "time") {
    out$phi[k - 1L] <- out$phi_low[k - 1L] <- out$phi_high[k - 1L] <- NA
  }
  out$recruits <- c(out$N[-1] - out$phi[-k] * out$N[-k], NA)
  new_pop_result(out, "robust_design", meta = list(cjs = cj$est),
                 required = c("primary", "N"))
}
