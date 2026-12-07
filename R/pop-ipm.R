# Integral projection models built from individual size and fate data.

#' Integral projection model from individual data
#'
#' `pop_ipm()` builds a simple size-structured integral projection model
#' (IPM) from individual-level data, following Easterling et al. (2000)
#' and Merow et al. (2014). Survival is a logistic regression on size,
#' growth is a normal linear regression of next size on current size
#' (among survivors), offspring number is a Poisson regression on size
#' and recruit sizes are normal. The kernel
#' \deqn{K(z', z) = s(z)\, g(z' \mid z) + p_e\, f(z)\, c(z')}
#' is discretised with the midpoint rule on `n_mesh` cells. Growth and
#' recruit size densities are renormalised on the mesh so that no
#' individuals are lost off its edges (eviction; Williams et al., 2012).
#'
#' Rows with a missing `size` and a known `size_next` are treated as new
#' recruits, which is the usual layout of IPM census data.
#'
#' @param .data A data frame with one row per individual and census.
#' @param size,size_next <[`tidy-select`][dplyr::dplyr_tidy_select]> Size
#'   at time \eqn{t} and \eqn{t + 1} (on the scale used for modelling, often
#'   log size).
#' @param surv <[`tidy-select`][dplyr::dplyr_tidy_select]> Survival from
#'   \eqn{t} to \eqn{t + 1} (0 or 1).
#' @param fec <[`tidy-select`][dplyr::dplyr_tidy_select]> Number of
#'   offspring (for example seeds) produced at time \eqn{t}.
#' @param establishment Probability that an offspring becomes a recruit
#'   at the next census. `NULL` estimates it as the number of recruits
#'   divided by the total number of offspring.
#' @param n_mesh Number of mesh cells.
#' @param lower,upper Limits of the size range. `NULL` uses the observed
#'   range extended by 10 percent.
#'
#' @return A `<pop_result>` with one row and columns `lambda`,
#'   `damping_ratio`, `establishment`, `n_mesh`, `lower`, `upper` and the
#'   list columns `matrix` (the discretised kernel), `mat_u` (survival and
#'   growth), `mat_f` (reproduction) and `mesh` (cell midpoints). Pass it
#'   to [pop_mpm()] to use the matrix tools, for example
#'   `pop_mpm(fit, matrix, mat_u, mat_f)`. [tidy()][tidy.pop_result] gives
#'   the vital rate regressions, [augment()][augment.pop_result] the stable
#'   size distribution and reproductive value, and `autoplot()` the kernel.
#' @references Easterling, M. R., Ellner, S. P. and Dixon, P. M. (2000).
#'   Size-specific sensitivity: applying a new structured population model.
#'   *Ecology*, 81, 694-708.
#'   \doi{10.1890/0012-9658(2000)081[0694:SSSAAN]2.0.CO;2}
#'
#'   Merow, C. et al. (2014). Advancing population ecology with integral
#'   projection models: a practical guide. *Methods in Ecology and
#'   Evolution*, 5, 99-110. \doi{10.1111/2041-210X.12146}
#'
#'   Williams, J. L., Miller, T. E. X. and Ellner, S. P. (2012). Avoiding
#'   unintentional eviction from integral projection models. *Ecology*, 93,
#'   2008-2014. \doi{10.1890/11-2147.1}
#' @family matrix models
#' @export
#' @examples
#' fit <- pop_ipm(ipm_plants, size, size_next, surv, fec, n_mesh = 80)
#' fit
#' tidy(fit)
#' fit |> pop_mpm(matrix, mat_u, mat_f) |> pop_life_history()
pop_ipm <- function(.data, size, size_next, surv, fec, establishment = NULL, n_mesh = 100,
                    lower = NULL, upper = NULL) {
  check_data_frame(.data)
  cols <- c(
    size = select_one(.data, {{ size }}, arg = "size"),
    size_next = select_one(.data, {{ size_next }}, arg = "size_next"),
    surv = select_one(.data, {{ surv }}, arg = "surv"),
    fec = select_one(.data, {{ fec }}, arg = "fec")
  )
  for (nm in names(cols)) check_numeric_col(.data, cols[[nm]], nm)
  check_whole_number(n_mesh, min = 10)
  d <- data.frame(
    size = .data[[cols[["size"]]]], size_next = .data[[cols[["size_next"]]]],
    surv = .data[[cols[["surv"]]]], fec = .data[[cols[["fec"]]]]
  )
  adults <- d[!is.na(d$size), , drop = FALSE]
  recruits <- d$size_next[is.na(d$size) & !is.na(d$size_next)]
  if (length(recruits) < 2L) {
    cli::cli_abort("At least two recruits (rows with missing {.arg size}) are needed.")
  }
  if (!all(adults$surv[!is.na(adults$surv)] %in% c(0, 1))) {
    cli::cli_abort("{.arg surv} must be 0 or 1.")
  }
  s_fit <- stats::glm(surv ~ size, family = stats::binomial(), data = adults)
  grow <- adults[adults$surv %in% 1 & !is.na(adults$size_next), , drop = FALSE]
  g_fit <- stats::lm(size_next ~ size, data = grow)
  g_sd <- summary(g_fit)$sigma
  f_dat <- adults[!is.na(adults$fec), , drop = FALSE]
  f_fit <- stats::glm(fec ~ size, family = stats::poisson(), data = f_dat)
  rec_mean <- mean(recruits)
  rec_sd <- stats::sd(recruits)
  if (is.null(establishment)) {
    establishment <- length(recruits) / sum(f_dat$fec)
  }
  check_probability(establishment)
  all_sizes <- c(d$size, d$size_next)
  rng <- range(all_sizes, na.rm = TRUE)
  pad <- 0.1 * diff(rng)
  lower <- lower %||% (rng[1] - pad)
  upper <- upper %||% (rng[2] + pad)
  h <- (upper - lower) / n_mesh
  mesh <- lower + h * (seq_len(n_mesh) - 0.5)
  nd <- data.frame(size = mesh)
  s_z <- stats::predict(s_fit, nd, type = "response")
  mu_g <- stats::predict(g_fit, nd)
  gmat <- outer(mesh, mu_g, function(zp, mu) stats::dnorm(zp, mu, g_sd)) * h
  gmat <- sweep(gmat, 2, colSums(gmat), `/`)
  pmat <- sweep(gmat, 2, s_z, `*`)
  f_z <- stats::predict(f_fit, nd, type = "response")
  c_z <- stats::dnorm(mesh, rec_mean, rec_sd) * h
  c_z <- c_z / sum(c_z)
  fmat <- establishment * outer(c_z, f_z)
  kmat <- pmat + fmat
  nm <- sprintf("z%03d", seq_len(n_mesh))
  dimnames(kmat) <- dimnames(pmat) <- dimnames(fmat) <- list(nm, nm)
  ev <- dominant_eigen(kmat)
  out <- tibble::tibble(
    lambda = ev$lambda, damping_ratio = ev$damping, establishment = establishment,
    n_mesh = as.integer(n_mesh), lower = lower, upper = upper,
    matrix = list(kmat), mat_u = list(pmat), mat_f = list(fmat), mesh = list(mesh)
  )
  coefs <- vctrs::vec_rbind(
    glm_tidy(s_fit, "survival"), glm_tidy(g_fit, "growth"), glm_tidy(f_fit, "fecundity"),
    tibble::tibble(process = c("growth", "recruit_size", "recruit_size", "establishment"),
                   term = c("sd", "mean", "sd", "probability"),
                   estimate = c(g_sd, rec_mean, rec_sd, establishment),
                   std.error = NA_real_, statistic = NA_real_, p.value = NA_real_)
  )
  aug <- tibble::tibble(size = mesh, stable_dist = ev$w / h, repro_value = ev$v,
                        survival = s_z, growth_mean = mu_g, fecundity = f_z)
  new_pop_result(out, "ipm", meta = list(tidy = coefs, augment = aug),
                 required = c("lambda", "matrix"))
}

glm_tidy <- function(fit, process) {
  cf <- summary(fit)$coefficients
  tibble::tibble(process = process, term = rownames(cf), estimate = cf[, 1],
                 std.error = cf[, 2], statistic = cf[, 3], p.value = cf[, 4])
}
