# Metapopulations: Levins dynamics, the incidence function model and
# metapopulation capacity.

#' Levins metapopulation model from occupancy time series
#'
#' `pop_levins()` estimates the colonisation and extinction parameters of
#' a discrete-time Levins (1969) metapopulation from repeated surveys of
#' patch occupancy. An occupied patch goes extinct with probability
#' \eqn{e} each step and an empty patch is colonised with probability
#' \eqn{1 - \exp(-c\, p_t)}, where \eqn{p_t} is the fraction of patches
#' occupied. Both are estimated by maximum likelihood from the observed
#' transitions. The equilibrium occupancy \eqn{p^*} solves
#' \eqn{p = p(1 - e) + (1 - p)(1 - e^{-cp})}; in continuous time this
#' reduces to Levins' \eqn{p^* = 1 - e/c}.
#'
#' @param .data A data frame with one row per patch and survey.
#' @param patch,time,occupied <[`tidy-select`][dplyr::dplyr_tidy_select]>
#'   Columns with the patch identifier, survey time and occupancy (0 or 1,
#'   or logical).
#' @param .by <[`tidy-select`][dplyr::dplyr_tidy_select]> Optional columns
#'   identifying separate metapopulations.
#'
#' @return A `<pop_result>` with one row per metapopulation and columns
#'   `extinction` (\eqn{e}), `colonisation` (\eqn{c}), `p_star`,
#'   `p_star_levins` (\eqn{1 - e/c}), `p_mean` (mean observed occupancy),
#'   `n_transitions` and `loglik`.
#' @references Levins, R. (1969). Some demographic and genetic consequences
#'   of environmental heterogeneity for biological control. *Bulletin of
#'   the Entomological Society of America*, 15, 237-240.
#'   \doi{10.1093/besa/15.3.237}
#' @family metapopulations
#' @export
#' @examples
#' pop_levins(metapop_sim, patch, year, occupied)
pop_levins <- function(.data, patch, time, occupied, .by = NULL) {
  check_data_frame(.data)
  p_col <- select_one(.data, {{ patch }}, arg = "patch")
  t_col <- select_one(.data, {{ time }}, arg = "time")
  o_col <- select_one(.data, {{ occupied }}, arg = "occupied")
  by <- select_by(.data, {{ .by }})
  out <- by_group(.data, by, function(d) {
    occ <- as.numeric(d[[o_col]])
    if (!all(occ[!is.na(occ)] %in% c(0, 1))) {
      cli::cli_abort("{.arg occupied} must be 0 or 1.", call = NULL)
    }
    times <- sort(unique(d[[t_col]]))
    if (length(times) < 2L) cli::cli_abort("At least two surveys are needed.", call = NULL)
    wide <- tapply(occ, list(as.character(d[[p_col]]), match(d[[t_col]], times)), mean)
    from <- wide[, -ncol(wide), drop = FALSE]
    to <- wide[, -1, drop = FALSE]
    pt <- colMeans(from, na.rm = TRUE)
    pmat <- matrix(pt, nrow(from), ncol(from), byrow = TRUE)
    ok <- !is.na(from) & !is.na(to)
    occ1 <- ok & from == 1
    occ0 <- ok & from == 0
    n_ext <- sum(to[occ1] == 0)
    e <- n_ext / max(sum(occ1), 1)
    col_y <- to[occ0]
    col_p <- pmat[occ0]
    nll <- function(lc) {
      pc <- pmin(pmax(1 - exp(-exp(lc) * col_p), 1e-12), 1 - 1e-12)
      -sum(col_y * log(pc) + (1 - col_y) * log1p(-pc))
    }
    opt <- stats::optimize(nll, c(-10, 10))
    cc <- exp(opt$minimum)
    ll_e <- if (e > 0 && e < 1) n_ext * log(e) + (sum(occ1) - n_ext) * log1p(-e) else 0
    f <- function(p) p * (1 - e) + (1 - p) * (1 - exp(-cc * p)) - p
    p_star <- if (f(1e-6) > 0 && f(1) < 0) stats::uniroot(f, c(1e-6, 1))$root else 0
    tibble::tibble(
      extinction = e, colonisation = cc, p_star = p_star, p_star_levins = max(0, 1 - e / cc),
      p_mean = mean(occ, na.rm = TRUE), n_transitions = sum(ok), loglik = ll_e - opt$objective
    )
  })
  new_pop_result(out, "levins", meta = list(by = by), required = "colonisation")
}

pair_dist <- function(x, y) {
  as.matrix(stats::dist(cbind(x, y)))
}

ifm_connectivity <- function(d, occ, area, alpha, b) {
  k <- exp(-alpha * d)
  diag(k) <- 0
  as.vector(k %*% (occ * area^b))
}

#' Incidence function model
#'
#' `pop_ifm()` fits Hanski's (1994) incidence function model (IFM) to a
#' snapshot of patch occupancy. The incidence (long-run probability of
#' occupancy) of patch \eqn{i} is
#' \deqn{J_i = \frac{1}{1 + e' / (S_i^2 A_i^x)}}
#' with connectivity \eqn{S_i = \sum_{j \ne i} O_j \exp(-\alpha d_{ij})
#' A_j^b}, where \eqn{O_j} is occupancy, \eqn{A} is patch area and
#' \eqn{d_{ij}} the distance between patches. The model is linear on the
#' logit scale, \eqn{\mathrm{logit}\, J_i = -\log e' + 2\log S_i + x \log A_i},
#' and is fitted as a binomial GLM with \eqn{2\log S_i} as an offset;
#' \eqn{\alpha} (the inverse of the mean dispersal distance) is estimated
#' by profile likelihood unless given. The extinction parameters are
#' split as \eqn{e = A_0^x} (so patches of area \eqn{A_0} go extinct with
#' certainty) and \eqn{y^2 = e'/e}, for use in [pop_ifm_sim()].
#'
#' @param .data A data frame with one row per patch.
#' @param x,y,area,occupied <[`tidy-select`][dplyr::dplyr_tidy_select]>
#'   Columns with patch coordinates, patch area and occupancy (0 or 1).
#' @param alpha Dispersal parameter (in inverse distance units). `NULL`
#'   estimates it.
#' @param b Scaling of emigration with source patch area.
#' @param a0 Minimum patch area for persistence. `NULL` uses the smallest
#'   occupied patch.
#'
#' @return A `<pop_result>` with one row and columns `alpha`, `x_area`
#'   (the area exponent \eqn{x}), `e_prime`, `e`, `y2`, `a0`, `n_patches`,
#'   `n_occupied`, `loglik` and `aic`. [augment()][augment.pop_result]
#'   gives each patch's connectivity and fitted incidence.
#' @references Hanski, I. (1994). A practical model of metapopulation
#'   dynamics. *Journal of Animal Ecology*, 63, 151-162.
#'   \doi{10.2307/5591}
#' @family metapopulations
#' @export
#' @examples
#' snap <- dplyr::filter(metapop_sim, year == 10)
#' fit <- pop_ifm(snap, x, y, area, occupied)
#' fit
#' head(augment(fit))
pop_ifm <- function(.data, x, y, area, occupied, alpha = NULL, b = 0.5, a0 = NULL) {
  check_data_frame(.data)
  xs <- check_numeric_col(.data, select_one(.data, {{ x }}, arg = "x"), "x")
  ys <- check_numeric_col(.data, select_one(.data, {{ y }}, arg = "y"), "y")
  ar <- check_numeric_col(.data, select_one(.data, {{ area }}, arg = "area"), "area")
  occ <- as.numeric(.data[[select_one(.data, {{ occupied }}, arg = "occupied")]])
  if (anyNA(c(xs, ys, ar, occ)) || any(ar <= 0) || !all(occ %in% c(0, 1))) {
    cli::cli_abort("Coordinates and areas must be complete, areas positive, occupancy 0 or 1.")
  }
  if (sum(occ) < 2L || sum(occ) == length(occ)) {
    cli::cli_abort("The IFM needs at least two occupied and one empty patch.")
  }
  d <- pair_dist(xs, ys)
  fit_alpha <- function(al) {
    s <- ifm_connectivity(d, occ, ar, al, b)
    off <- 2 * log(pmax(s, 1e-12))
    suppressWarnings(stats::glm(occ ~ log(ar), family = stats::binomial(), offset = off))
  }
  if (is.null(alpha)) {
    dd <- d[upper.tri(d)]
    grid <- exp(seq(log(0.1 / max(dd)), log(10 / min(dd[dd > 0])), length.out = 40))
    ll <- vapply(grid, function(al) as.numeric(stats::logLik(fit_alpha(al))), numeric(1))
    i <- which.max(ll)
    rng <- c(log(grid[max(1, i - 1)]), log(grid[min(length(grid), i + 1)]))
    opt <- stats::optimize(function(la) -as.numeric(stats::logLik(fit_alpha(exp(la)))), rng)
    alpha <- exp(opt$minimum)
    n_par <- 3L
  } else {
    check_positive_number(alpha)
    n_par <- 2L
  }
  m <- fit_alpha(alpha)
  cf <- stats::coef(m)
  x_area <- unname(cf[2])
  e_prime <- exp(-unname(cf[1]))
  a0 <- a0 %||% min(ar[occ == 1])
  e <- a0^x_area
  s <- ifm_connectivity(d, occ, ar, alpha, b)
  ll <- as.numeric(stats::logLik(m))
  out <- tibble::tibble(
    alpha = alpha, x_area = x_area, e_prime = e_prime, e = e, y2 = e_prime / e, a0 = a0,
    n_patches = length(occ), n_occupied = sum(occ), loglik = ll, aic = -2 * ll + 2 * n_par
  )
  aug <- tibble::tibble(x = xs, y = ys, area = ar, occupied = occ, connectivity = s,
                        .fitted = stats::fitted(m))
  tidy_tbl <- glm_tidy(m, "incidence")[, -1]
  new_pop_result(out, "ifm", meta = list(augment = aug, tidy = tidy_tbl, b = b, d = d),
                 required = "alpha")
}

#' Simulate incidence function model dynamics
#'
#' `pop_ifm_sim()` simulates patch occupancy forward in time from a fitted
#' [pop_ifm()], with colonisation probability
#' \eqn{C_i = S_i^2 / (S_i^2 + y^2)} and extinction probability
#' \eqn{E_i = \min(1, e / A_i^x)}, optionally reduced by the rescue effect
#' to \eqn{(1 - C_i) E_i} (Hanski, 1994).
#'
#' @param fit A `<pop_result>` from [pop_ifm()].
#' @param years Number of years to simulate.
#' @param nsim Number of replicate simulations.
#' @param rescue Include the rescue effect?
#'
#' @return A tibble with columns `sim`, `year`, `n_occupied` and
#'   `p_occupied`, starting from the observed occupancy at year 0.
#' @family metapopulations
#' @export
#' @examples
#' set.seed(1)
#' fit <- pop_ifm(dplyr::filter(metapop_sim, year == 10), x, y, area, occupied)
#' sims <- pop_ifm_sim(fit, years = 50, nsim = 20)
#' tail(sims)
pop_ifm_sim <- function(fit, years = 100, nsim = 100, rescue = TRUE) {
  if (!is_pop_result(fit) || !identical(pop_meta(fit)$analysis, "ifm")) {
    cli::cli_abort("{.arg fit} must come from {.fn pop_ifm}.")
  }
  check_whole_number(years)
  check_whole_number(nsim)
  meta <- pop_meta(fit)
  aug <- meta$augment
  par <- fit[1, , drop = FALSE]
  ext <- pmin(1, par$e / aug$area^par$x_area)
  sims <- lapply(seq_len(nsim), function(s) {
    occ <- aug$occupied
    n_occ <- numeric(years + 1L)
    n_occ[1] <- sum(occ)
    for (t in seq_len(years)) {
      si <- ifm_connectivity(meta$d, occ, aug$area, par$alpha, meta$b)
      ci <- si^2 / (si^2 + par$y2)
      ei <- if (rescue) (1 - ci) * ext else ext
      u <- stats::runif(length(occ))
      occ <- ifelse(occ == 1, as.numeric(u > ei), as.numeric(u < ci))
      n_occ[t + 1L] <- sum(occ)
    }
    tibble::tibble(sim = s, year = 0:years, n_occupied = n_occ,
                   p_occupied = n_occ / length(occ))
  })
  vctrs::vec_rbind(!!!sims)
}

#' Metapopulation capacity of a fragmented landscape
#'
#' `pop_metapop_capacity()` computes the metapopulation capacity
#' \eqn{\lambda_M} of Hanski and Ovaskainen (2000): the leading eigenvalue
#' of the landscape matrix with elements
#' \eqn{m_{ij} = \exp(-\alpha d_{ij}) A_i A_j} for \eqn{i \ne j}. A species
#' persists when \eqn{\lambda_M > e/c}, its extinction-to-colonisation
#' ratio. The squared elements of the leading eigenvector give each
#' patch's contribution to persistence, which ranks patches for
#' conservation.
#'
#' @param .data A data frame with one row per patch.
#' @param x,y,area <[`tidy-select`][dplyr::dplyr_tidy_select]> Patch
#'   coordinates and areas.
#' @param alpha Dispersal parameter (inverse of mean dispersal distance).
#'
#' @return A `<pop_result>` with one row and columns `capacity` and
#'   `n_patches`. [augment()][augment.pop_result] gives each patch's
#'   `patch_value` (summing to 1).
#' @references Hanski, I. and Ovaskainen, O. (2000). The metapopulation
#'   capacity of a fragmented landscape. *Nature*, 404, 755-758.
#'   \doi{10.1038/35008063}
#' @family metapopulations
#' @export
#' @examples
#' patches <- dplyr::filter(metapop_sim, year == 1)
#' cap <- pop_metapop_capacity(patches, x, y, area, alpha = 1)
#' cap
pop_metapop_capacity <- function(.data, x, y, area, alpha) {
  check_data_frame(.data)
  xs <- check_numeric_col(.data, select_one(.data, {{ x }}, arg = "x"), "x")
  ys <- check_numeric_col(.data, select_one(.data, {{ y }}, arg = "y"), "y")
  ar <- check_numeric_col(.data, select_one(.data, {{ area }}, arg = "area"), "area")
  check_positive_number(alpha)
  m <- exp(-alpha * pair_dist(xs, ys)) * outer(ar, ar)
  diag(m) <- 0
  ev <- eigen(m, symmetric = TRUE)
  v <- ev$vectors[, 1]^2
  out <- tibble::tibble(capacity = ev$values[1], n_patches = length(ar))
  aug <- vctrs::vec_cbind(tibble::as_tibble(.data), tibble::tibble(patch_value = v / sum(v)))
  new_pop_result(out, "metapop_capacity", meta = list(augment = aug), required = "capacity")
}
