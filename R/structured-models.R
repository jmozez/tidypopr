# Matrix population models: construction, asymptotic analysis, perturbation
# analysis, life history traits, LTRE, projection and stochastic dynamics.

# Atomic columns of an MPM tibble, with a `.row` index, used as keys.
mpm_keys <- function(x) {
  df <- tibble::as_tibble(strip_pop(x))
  atomic <- vapply(df, function(col) is.atomic(col) && !is.matrix(col), logical(1))
  vctrs::vec_cbind(tibble::tibble(.row = seq_len(nrow(df))), df[atomic])
}

#' Build an age-structured Leslie matrix
#'
#' `pop_leslie()` builds a Leslie matrix from age-specific survival and
#' fecundity. Fecundities fill the first row and survival probabilities
#' fill the subdiagonal. If `survival` has the same length as `fecundity`,
#' its last element is the survival of the final, open-ended age class
#' (a "plus group") and sits in the bottom-right corner.
#'
#' @param survival Survival probabilities from each age class to the next.
#' @param fecundity Per-capita fecundities of each age class (in the units
#'   of the census: for a post-breeding census these include first-year
#'   survival).
#'
#' @return A square matrix with dimnames `age1`, `age2`, and so on.
#' @references Leslie, P. H. (1945). On the use of matrices in certain
#'   population mathematics. *Biometrika*, 33, 183-212.
#'   \doi{10.1093/biomet/33.3.183}
#' @family matrix models
#' @export
#' @examples
#' pop_leslie(survival = c(0.5, 0.7, 0.8), fecundity = c(0, 1.2, 2.5, 3))
#' pop_leslie(survival = c(0.5, 0.7, 0.8), fecundity = c(0, 1.2, 2.5))
pop_leslie <- function(survival, fecundity) {
  k <- length(fecundity)
  if (!is.numeric(survival) || !is.numeric(fecundity) || anyNA(c(survival, fecundity))) {
    cli::cli_abort("{.arg survival} and {.arg fecundity} must be numeric with no missing values.")
  }
  if (!length(survival) %in% c(k - 1L, k) || k < 2L) {
    cli::cli_abort(
      "{.arg survival} must have length {k - 1} or {k} (one less than or equal to {.arg fecundity})."
    )
  }
  if (any(survival < 0 | survival > 1) || any(fecundity < 0)) {
    cli::cli_abort("Survival must lie in [0, 1] and fecundity must be non-negative.")
  }
  a <- matrix(0, k, k)
  a[1, ] <- fecundity
  for (i in seq_len(k - 1L)) a[i + 1L, i] <- survival[i]
  if (length(survival) == k) a[k, k] <- survival[k]
  nm <- paste0("age", seq_len(k))
  dimnames(a) <- list(nm, nm)
  a
}

sens_matrix <- function(m) {
  e <- dominant_eigen(m)
  s <- outer(e$v, e$w) / sum(e$v * e$w)
  list(lambda = e$lambda, s = s, e = m * s / e$lambda)
}

#' Arguments shared by the matrix model functions
#'
#' @param x A [pop_mpm()] or a data frame with a list column of matrices.
#'   For a single matrix, use [pop_matrix()] instead.
#' @param matrix <[`tidy-select`][dplyr::dplyr_tidy_select]> The matrix
#'   column. Can be omitted for a `<pop_mpm>`.
#' @references Caswell, H. (2001). *Matrix Population Models:
#'   Construction, Analysis, and Interpretation*. 2nd edition. Sinauer,
#'   Sunderland.
#' @name matrix_model_args
#' @keywords internal
NULL

#' Life history traits from matrix population models
#'
#' `pop_life_history()` derives life history traits from the
#' survival-growth (\eqn{U}) and reproduction (\eqn{F}) submatrices, using
#' the fundamental matrix \eqn{N = (I - U)^{-1}} (Caswell, 2001). It
#' returns the net reproductive rate \eqn{R_0} (the dominant eigenvalue of
#' \eqn{FN}), the generation time \eqn{T = \log R_0 / \log\lambda}, the mean
#' life expectancy of an individual starting in `start` and the
#' probability that such an individual reaches a reproductive stage (one
#' with non-zero fecundity).
#'
#' @param x A [pop_mpm()] with `mat_u` and `mat_f` columns.
#' @param start Index of the stage at birth (default 1).
#'
#' @return `x` with new columns `lambda`, `r0`, `generation_time`,
#'   `life_expectancy` and `p_reproduce`.
#' @inherit matrix_model_args references
#' @family matrix models
#' @export
#' @examples
#' pop_life_history(mpm_classics)
pop_life_history <- function(x, start = 1) {
  if (!is_pop_mpm(x) || is.null(pop_meta(x)$u_col) || is.null(pop_meta(x)$f_col)) {
    cli::cli_abort("{.arg x} must be a {.cls pop_mpm} with {.arg mat_u} and {.arg mat_f} columns.")
  }
  check_whole_number(start)
  meta <- pop_meta(x)
  res <- lapply(seq_len(nrow(x)), function(i) {
    u <- x[[meta$u_col]][[i]]
    f <- x[[meta$f_col]][[i]]
    k <- nrow(u)
    if (start > k) cli::cli_abort("{.arg start} must be at most {k}.")
    if (any(colSums(u) > 1 + 1e-8)) {
      cli::cli_abort("Columns of the U matrix in row {i} sum to more than 1.")
    }
    nmat <- tryCatch(solve(diag(k) - u), error = function(e) NULL)
    if (is.null(nmat)) {
      return(c(NA, NA, NA, NA, NA))
    }
    lam <- dominant_eigen(u + f)$lambda
    r0 <- dominant_eigen(f %*% nmat)$lambda
    # Probability of reaching a reproductive stage: make those stages absorbing.
    repro <- colSums(f) > 0
    u_abs <- u
    u_abs[, repro] <- 0
    n_abs <- solve(diag(k) - u_abs)
    p_rep <- sum(n_abs[repro, start])
    c(lam, r0, if (r0 > 0 && lam != 1) log(r0) / log(lam) else NA, sum(nmat[, start]),
      min(p_rep, 1))
  })
  res <- do.call(rbind, res)
  x$lambda <- res[, 1]
  x$r0 <- res[, 2]
  x$generation_time <- res[, 3]
  x$life_expectancy <- res[, 4]
  x$p_reproduce <- res[, 5]
  x
}

#' Life table response experiment
#'
#' `pop_ltre()` decomposes the difference in \eqn{\lambda} between each
#' matrix and a reference into contributions from every matrix entry, with
#' the fixed-design LTRE of Caswell (2001):
#' \deqn{\lambda^{(m)} - \lambda^{(r)} \approx \sum_{ij}
#'   (a^{(m)}_{ij} - a^{(r)}_{ij})\, s_{ij}\big|_{(A^{(m)} + A^{(r)})/2}}
#' with sensitivities evaluated at the matrix midway between treatment and
#' reference.
#'
#' @inheritParams matrix_model_args
#' @param reference The reference matrix. `NULL` (the default) uses the
#'   element-wise mean of all matrices in `x`.
#' @param nonzero Keep only entries with a non-zero contribution?
#'
#' @return A `<pop_result>` with one row per matrix entry and columns
#'   `.row`, the atomic columns of `x`, `from`, `to`, `difference` and
#'   `contribution`. [glance()][glance.pop_result] gives, for each matrix,
#'   the observed difference in \eqn{\lambda} and the sum of contributions.
#' @inherit matrix_model_args references
#' @family matrix models
#' @export
#' @examples
#' ltre <- pop_ltre(mpm_hudsonia)
#' glance(ltre)
pop_ltre <- function(x, matrix = NULL, reference = NULL, nonzero = TRUE) {
  check_data_frame(x)
  col <- resolve_matrix_col(x, {{ matrix }})
  mats <- x[[col]]
  dims <- unique(vapply(mats, nrow, integer(1)))
  if (length(dims) != 1L) {
    cli::cli_abort("All matrices must have the same dimension for an LTRE.")
  }
  if (is.null(reference)) {
    reference <- Reduce(`+`, mats) / length(mats)
  }
  check_square_matrix(reference, arg = "reference")
  if (nrow(reference) != dims) {
    cli::cli_abort("{.arg reference} must be {dims} x {dims}.")
  }
  lam_ref <- dominant_eigen(reference)$lambda
  keys <- mpm_keys(x)
  summ <- lapply(mats, function(m) {
    s <- sens_matrix((m + reference) / 2)$s
    tibble::tibble(
      delta_lambda = dominant_eigen(m)$lambda - lam_ref, contribution_sum = sum((m - reference) * s)
    )
  })
  rows <- lapply(seq_along(mats), function(i) {
    m <- mats[[i]]
    nm <- stage_names(m)
    s <- sens_matrix((m + reference) / 2)$s
    diffm <- m - reference
    contrib <- diffm * s
    grid <- expand.grid(to = seq_along(nm), from = seq_along(nm))
    out <- tibble::tibble(
      from = nm[grid$from], to = nm[grid$to], difference = diffm[cbind(grid$to, grid$from)],
      contribution = contrib[cbind(grid$to, grid$from)]
    )
    if (nonzero) out <- out[out$contribution != 0, , drop = FALSE]
    out
  })
  out <- bind_key(keys, rows)
  glance_tbl <- vctrs::vec_cbind(keys, vctrs::vec_rbind(!!!summ))
  glance_tbl$lambda_reference <- lam_ref
  new_pop_result(out, "ltre", meta = list(glance = glance_tbl),
                 required = c(".row", "contribution"))
}

start_vector <- function(m, n0, call = rlang::caller_env()) {
  if (!is.numeric(n0) || anyNA(n0) || any(n0 < 0)) {
    cli::cli_abort("{.arg n0} must be non-negative numbers.", call = call)
  }
  if (length(n0) == 1L) {
    return(n0 * dominant_eigen(m)$w)
  }
  if (length(n0) != nrow(m)) {
    cli::cli_abort("{.arg n0} must have length 1 or {nrow(m)}.", call = call)
  }
  n0
}

env_probs <- function(probs, k, call = rlang::caller_env()) {
  if (is.null(probs)) {
    return(rep(1 / k, k))
  }
  if (!is.numeric(probs) || length(probs) != k || any(probs < 0) || sum(probs) <= 0) {
    cli::cli_abort("{.arg probs} must be {k} non-negative weights.", call = call)
  }
  probs / sum(probs)
}

#' Stochastic population growth rate
#'
#' `pop_stoch_lambda()` treats the matrices in each group as environmental
#' states drawn independently each year (with probabilities `probs`), and
#' estimates the stochastic growth rate \eqn{\log\lambda_s} in two ways:
#' by simulation (the long-run mean of \eqn{\log(N_{t+1}/N_t)}, Caswell
#' 2001) and by Tuljapurkar's small-noise approximation,
#' \deqn{\log\lambda_s \approx \log\bar\lambda - \frac{1}{2\bar\lambda^2}
#'   \sum_{ij}\sum_{kl} s_{ij} s_{kl}\, \mathrm{Cov}(a_{ij}, a_{kl})}
#' where \eqn{\bar\lambda} and \eqn{s} come from the mean matrix.
#'
#' @inheritParams matrix_model_args
#' @param years Length of the simulation.
#' @param burnin Initial years discarded from the simulation.
#' @param probs Probabilities of each environmental state (matrix within a
#'   group). `NULL` means equal.
#' @param level Confidence level for the simulation estimate.
#' @param .by <[`tidy-select`][dplyr::dplyr_tidy_select]> Optional columns
#'   defining separate sets of matrices (for example species).
#'
#' @return A `<pop_result>` with one row per group and columns
#'   `n_matrices`, `lambda_mean_matrix`, `log_lambda_s`, `conf.low`,
#'   `conf.high`, `log_lambda_s_tuljapurkar` and `lambda_s`.
#' @references Tuljapurkar, S. D. (1982). Population dynamics in variable
#'   environments. III. Evolutionary dynamics of r-selection. *Theoretical
#'   Population Biology*, 21, 141-165. \doi{10.1016/0040-5809(82)90010-7}
#' @inherit matrix_model_args references
#' @family matrix models
#' @family viability
#' @export
#' @examples
#' set.seed(1)
#' pop_stoch_lambda(mpm_hudsonia, years = 5000)
pop_stoch_lambda <- function(x, matrix = NULL, years = 10000, burnin = 100, probs = NULL,
                             level = 0.95, .by = NULL) {
  check_data_frame(x)
  col <- resolve_matrix_col(x, {{ matrix }})
  by <- select_by(x, {{ .by }})
  check_whole_number(years, min = 100)
  check_whole_number(burnin, min = 0)
  check_level(level)
  out <- by_group(x, by, function(d) {
    mats <- d[[col]]
    k <- length(mats)
    p <- env_probs(probs, k)
    mbar <- Reduce(`+`, Map(`*`, mats, p))
    sm <- sens_matrix(mbar)
    # Tuljapurkar: covariance of entries across environments.
    vecs <- vapply(mats, as.vector, numeric(length(mbar)))
    vecs <- matrix(vecs, nrow = length(mbar))
    centred <- vecs - as.vector(mbar)
    cov_a <- centred %*% (p * t(centred))
    svec <- as.vector(sm$s)
    tulj <- log(sm$lambda) - as.numeric(t(svec) %*% cov_a %*% svec) / (2 * sm$lambda^2)
    # Simulation.
    nvec <- dominant_eigen(mbar)$w
    states <- sample.int(k, years + burnin, replace = TRUE, prob = p)
    growth <- numeric(years + burnin)
    for (t in seq_along(states)) {
      nvec <- mats[[states[t]]] %*% nvec
      tot <- sum(nvec)
      growth[t] <- log(tot)
      nvec <- nvec / tot
    }
    g <- growth[-seq_len(burnin)]
    est <- mean(g)
    # Batch means for the Monte Carlo standard error.
    nb <- 20L
    batches <- vapply(split(g, cut(seq_along(g), nb, labels = FALSE)), mean, numeric(1))
    se <- stats::sd(batches) / sqrt(nb)
    z <- z_quantile(level)
    tibble::tibble(
      n_matrices = k, lambda_mean_matrix = sm$lambda, log_lambda_s = est,
      conf.low = est - z * se, conf.high = est + z * se,
      log_lambda_s_tuljapurkar = tulj, lambda_s = exp(est)
    )
  })
  new_pop_result(out, "stoch_lambda", meta = list(by = by), required = "log_lambda_s")
}

#' Matrix-based population viability analysis
#'
#' `pop_pva_matrix()` simulates stochastic projections in which each year's
#' matrix is drawn from the matrices in a group (environmental
#' stochasticity), optionally with demographic stochasticity (binomial
#' survival and Poisson reproduction, which needs `mat_u` and `mat_f`
#' columns in a [pop_mpm()]). It reports the cumulative probability of
#' quasi-extinction, that is of the total population (or the stages in
#' `stages`) falling below `threshold`.
#'
#' @inheritParams pop_stoch_lambda
#' @param n0 Starting population: one value per stage, or a single total
#'   spread over the stable stage distribution of the mean matrix.
#' @param years Projection horizon.
#' @param threshold Quasi-extinction threshold.
#' @param nsim Number of replicate simulations.
#' @param stages Stages counted against the threshold (indices or names).
#'   `NULL` counts all stages.
#' @param demographic Add demographic stochasticity?
#'
#' @return A `<pop_result>` with one row per group and columns
#'   `p_quasi_extinction` (by `years`), `median_final_n`,
#'   `mean_log_growth` and `nsim`. [augment()][augment.pop_result]
#'   returns the cumulative risk curve, and `autoplot()` draws it.
#' @references Morris, W. F. and Doak, D. F. (2002). *Quantitative
#'   Conservation Biology*. Sinauer, Sunderland.
#' @family viability
#' @export
#' @examples
#' set.seed(2)
#' pva <- pop_pva_matrix(mpm_hudsonia, n0 = 500, years = 50, threshold = 50, nsim = 200)
#' pva
pop_pva_matrix <- function(x, n0, years = 50, threshold = 1, nsim = 1000, matrix = NULL,
                    probs = NULL, stages = NULL, demographic = FALSE, .by = NULL) {
  check_data_frame(x)
  col <- resolve_matrix_col(x, {{ matrix }})
  by <- select_by(x, {{ .by }})
  check_whole_number(years)
  check_whole_number(nsim)
  check_positive_number(threshold, allow_zero = TRUE)
  if (demographic && (!is_pop_mpm(x) || is.null(pop_meta(x)$u_col) ||
                        is.null(pop_meta(x)$f_col))) {
    cli::cli_abort("Demographic stochasticity needs a {.cls pop_mpm} with U and F columns.")
  }
  meta <- pop_meta(x)
  sp <- split_rows(x, by)
  curves <- list()
  rows <- list()
  for (g in seq_along(sp$rows)) {
    d <- x[sp$rows[[g]], , drop = FALSE]
    mats <- d[[col]]
    k <- length(mats)
    p <- env_probs(probs, k)
    mbar <- Reduce(`+`, Map(`*`, mats, p))
    nstart <- start_vector(mbar, n0)
    idx <- if (is.null(stages)) seq_along(nstart) else if (is.character(stages)) {
      match(stages, stage_names(mbar))
    } else {
      stages
    }
    if (anyNA(idx)) cli::cli_abort("Unknown {.arg stages}.")
    first_hit <- rep(NA_integer_, nsim)
    final <- numeric(nsim)
    for (s in seq_len(nsim)) {
      nvec <- nstart
      states <- sample.int(k, years, replace = TRUE, prob = p)
      for (t in seq_len(years)) {
        if (demographic) {
          nvec <- demographic_step(d[[meta$u_col]][[states[t]]],
                                   d[[meta$f_col]][[states[t]]], nvec)
        } else {
          nvec <- as.vector(mats[[states[t]]] %*% nvec)
        }
        if (is.na(first_hit[s]) && sum(nvec[idx]) < threshold) first_hit[s] <- t
      }
      final[s] <- sum(nvec)
    }
    risk <- vapply(seq_len(years), function(t) mean(!is.na(first_hit) & first_hit <= t),
                   numeric(1))
    key <- sp$key[g, , drop = FALSE]
    rows[[g]] <- tibble::tibble(
      p_quasi_extinction = risk[years], median_final_n = stats::median(final),
      mean_log_growth = mean(log(pmax(final, 1e-12) / sum(nstart)) / years), nsim = nsim
    )
    se <- sqrt(risk * (1 - risk) / nsim)
    curves[[g]] <- list(key = key, data = tibble::tibble(
      time = seq_len(years), risk = risk, .lower = pmax(0, risk - 1.96 * se),
      .upper = pmin(1, risk + 1.96 * se)
    ))
  }
  out <- bind_key(sp$key, rows)
  new_pop_result(out, "pva_matrix", meta = list(fits = curves, by = by),
                 required = c(by, "p_quasi_extinction"))
}

demographic_step <- function(u, f, nvec) {
  nvec <- round(nvec)
  k <- length(nvec)
  out <- numeric(k)
  for (j in seq_len(k)) {
    if (nvec[j] <= 0) next
    surv <- u[, j]
    # Multinomial fates: each individual goes to a stage or dies.
    probs <- c(surv, max(0, 1 - sum(surv)))
    fates <- stats::rmultinom(1, nvec[j], probs)[seq_len(k)]
    out <- out + fates
    out <- out + stats::rpois(k, f[, j] * nvec[j])
  }
  out
}
