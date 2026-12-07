# Drift and selection, isolation by distance and bottleneck tests.

#' Wright-Fisher simulation of drift, selection, mutation and migration
#'
#' `pop_wright_fisher()` simulates the frequency of allele \eqn{A} at a
#' biallelic locus in a Wright-Fisher population of \eqn{N_e} diploid
#' individuals. Each generation applies, in order, viability selection
#' with genotype fitnesses \eqn{w_{AA} = 1 + s}, \eqn{w_{Aa} = 1 + hs},
#' \eqn{w_{aa} = 1}; mutation (\eqn{A \to a} at rate `mu` and
#' \eqn{a \to A} at rate `nu`); island-model migration (a fraction `m`
#' of genes replaced from a source with frequency `p_migrant`); and
#' binomial sampling of \eqn{2N_e} genes.
#'
#' @param ne Effective population size (diploid individuals).
#' @param generations Number of generations.
#' @param p0 Starting frequency of allele \eqn{A}.
#' @param s,h Selection coefficient and dominance.
#' @param mu,nu Forward and backward mutation rates.
#' @param m,p_migrant Migration rate and allele frequency of migrants.
#' @param nsim Number of replicate populations.
#'
#' @return A `<pop_result>` with columns `sim`, `generation`, `p` and
#'   `het` (expected heterozygosity \eqn{2p(1-p)}). [glance()][glance.pop_result]
#'   summarises fixation and loss, and `autoplot()` draws the
#'   trajectories.
#' @references Fisher, R. A. (1930). *The Genetical Theory of Natural
#'   Selection*. Clarendon Press, Oxford.
#'
#'   Wright, S. (1931). Evolution in Mendelian populations. *Genetics*, 16,
#'   97-159. \doi{10.1093/genetics/16.2.97}
#' @family drift and selection
#' @export
#' @examples
#' set.seed(1)
#' wf <- pop_wright_fisher(ne = 50, generations = 100, p0 = 0.5, s = 0.05, nsim = 20)
#' glance(wf)
#' autoplot(wf)
pop_wright_fisher <- function(ne = 100, generations = 100, p0 = 0.5, s = 0, h = 0.5,
                              mu = 0, nu = 0, m = 0, p_migrant = 0.5, nsim = 10) {
  check_positive_number(ne)
  check_whole_number(generations)
  check_probability(p0)
  check_probability(mu)
  check_probability(nu)
  check_probability(m)
  check_probability(p_migrant)
  check_whole_number(nsim)
  if (s <= -1) cli::cli_abort("{.arg s} must be greater than -1.")
  n_genes <- round(2 * ne)
  p <- matrix(NA_real_, generations + 1L, nsim)
  p[1, ] <- p0
  for (t in seq_len(generations)) {
    x <- p[t, ]
    q <- 1 - x
    w_bar <- x^2 * (1 + s) + 2 * x * q * (1 + h * s) + q^2
    x <- (x^2 * (1 + s) + x * q * (1 + h * s)) / w_bar
    x <- x * (1 - mu) + (1 - x) * nu
    x <- (1 - m) * x + m * p_migrant
    p[t + 1L, ] <- stats::rbinom(nsim, n_genes, pmin(pmax(x, 0), 1)) / n_genes
  }
  out <- tibble::tibble(
    sim = rep(seq_len(nsim), each = generations + 1L),
    generation = rep(0:generations, times = nsim), p = as.vector(p),
    het = 2 * as.vector(p) * (1 - as.vector(p))
  )
  final <- p[generations + 1L, ]
  glance_tbl <- tibble::tibble(
    nsim = nsim, ne = ne, generations = generations, p_fixed = mean(final == 1),
    p_lost = mean(final == 0), mean_final_p = mean(final),
    het_ratio_observed = mean(out$het[out$generation == generations]) /
      max(2 * p0 * (1 - p0), 1e-12),
    het_ratio_expected = (1 - 1 / (2 * ne))^generations
  )
  new_pop_result(out, "wright_fisher", meta = list(glance = glance_tbl),
                 required = c("sim", "generation", "p"))
}

#' Fixation probability of a new or existing allele
#'
#' `pop_fixation_prob()` gives Kimura's (1962) diffusion approximation for
#' the probability that an allele at frequency `p0` eventually fixes under
#' additive selection (genotype fitnesses \eqn{1}, \eqn{1 + s},
#' \eqn{1 + 2s}) in a population of effective size \eqn{N_e} and census
#' size \eqn{N}:
#' \deqn{u(p) = \frac{1 - e^{-4 N_e s p}}{1 - e^{-4 N_e s}}}
#' For a new mutation, `p0` is \eqn{1/(2N)}. With \eqn{s = 0} the
#' probability is `p0`.
#'
#' @param ne Effective population size.
#' @param s Selection coefficient (per allele copy).
#' @param p0 Starting allele frequency. Defaults to a single new mutation.
#'
#' @return A numeric vector of probabilities.
#' @references Kimura, M. (1962). On the probability of fixation of mutant
#'   genes in a population. *Genetics*, 47, 713-719.
#'   \doi{10.1093/genetics/47.6.713}
#' @family drift and selection
#' @export
#' @examples
#' pop_fixation_prob(ne = 1000, s = c(-0.001, 0, 0.001, 0.01))
pop_fixation_prob <- function(ne, s, p0 = 1 / (2 * ne)) {
  if (!is.numeric(ne) || !is.numeric(s) || any(ne <= 0)) {
    cli::cli_abort("{.arg ne} must be positive and {.arg s} numeric.")
  }
  a <- 4 * ne * s
  out <- ifelse(abs(a) < 1e-10, p0, -expm1(-a * p0) / -expm1(-a))
  pmin(pmax(out, 0), 1)
}

haversine_km <- function(lon, lat) {
  rad <- pi / 180
  n <- length(lon)
  out <- matrix(0, n, n)
  for (i in seq_len(n)) {
    dlat <- (lat - lat[i]) * rad
    dlon <- (lon - lon[i]) * rad
    a <- sin(dlat / 2)^2 + cos(lat[i] * rad) * cos(lat * rad) * sin(dlon / 2)^2
    out[i, ] <- 2 * 6371.0088 * asin(pmin(1, sqrt(a)))
  }
  out
}

#' Isolation by distance
#'
#' `pop_ibd()` relates pairwise genetic differentiation to geographic
#' distance. Following Rousset (1997), \eqn{F_{ST}} values are linearised
#' as \eqn{F_{ST}/(1 - F_{ST})} and regressed on log distance (for
#' two-dimensional habitats) or distance (one-dimensional). Significance
#' is assessed with a Mantel test that permutes population labels.
#'
#' @param pairwise A `<pop_result>` from [pop_pairwise()].
#' @param coords A data frame with one row per population.
#' @param pop,x,y <[`tidy-select`][dplyr::dplyr_tidy_select]> Columns of
#'   `coords` with the population label and coordinates (projected, or
#'   longitude and latitude when `lonlat = TRUE`).
#' @param log_distance Use log distance (two-dimensional habitat)?
#' @param lonlat Are coordinates longitude and latitude (degrees)? Then
#'   great-circle distances in kilometres are used.
#' @param nperm Number of Mantel permutations.
#'
#' @return A `<pop_result>` with one row and columns `stat`, `slope`,
#'   `intercept`, `mantel_r`, `p_value`, `n_pairs` and `nperm`.
#'   [augment()][augment.pop_result] gives the pairs with their distance and
#'   response, and `autoplot()` draws the regression.
#' @references Rousset, F. (1997). Genetic differentiation and estimation
#'   of gene flow from F-statistics under isolation by distance.
#'   *Genetics*, 145, 1219-1228. \doi{10.1093/genetics/145.4.1219}
#'
#'   Mantel, N. (1967). The detection of disease clustering and a
#'   generalized regression approach. *Cancer Research*, 27, 209-220.
#' @family population genetics
#' @export
#' @examples
#' set.seed(1)
#' g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
#' pw <- pop_pairwise(g)
#' ibd <- pop_ibd(pw, nancy_coords, colony, x, y, nperm = 199)
#' ibd
pop_ibd <- function(pairwise, coords, pop, x, y, log_distance = TRUE, lonlat = FALSE,
                    nperm = 999) {
  if (!is_pop_result(pairwise) || !identical(pop_meta(pairwise)$analysis, "pairwise")) {
    cli::cli_abort("{.arg pairwise} must come from {.fn pop_pairwise}.")
  }
  check_data_frame(coords)
  check_whole_number(nperm, min = 9)
  labs <- as.character(coords[[select_one(coords, {{ pop }}, arg = "pop")]])
  xs <- check_numeric_col(coords, select_one(coords, {{ x }}, arg = "x"), "x")
  ys <- check_numeric_col(coords, select_one(coords, {{ y }}, arg = "y"), "y")
  pops <- sort(unique(c(pairwise$pop1, pairwise$pop2)))
  if (!all(pops %in% labs)) {
    cli::cli_abort("Every population in {.arg pairwise} needs coordinates.")
  }
  i <- match(pops, labs)
  dmat <- if (lonlat) haversine_km(xs[i], ys[i]) else pair_dist(xs[i], ys[i])
  stat <- pairwise$stat[1]
  gmat <- matrix(NA_real_, length(pops), length(pops))
  a <- match(pairwise$pop1, pops)
  b <- match(pairwise$pop2, pops)
  val <- pairwise$value
  if (stat == "fst") val <- val / (1 - val)
  gmat[cbind(a, b)] <- gmat[cbind(b, a)] <- val
  lt <- lower.tri(dmat)
  dist <- dmat[lt]
  if (log_distance) {
    if (any(dist <= 0)) cli::cli_abort("Distances must be positive for {.arg log_distance}.")
    dist <- log(dist)
  }
  resp <- gmat[lt]
  ok <- is.finite(resp) & is.finite(dist)
  r_obs <- stats::cor(dist[ok], resp[ok])
  perm <- vapply(seq_len(nperm), function(k) {
    o <- sample(length(pops))
    gp <- gmat[o, o][lt]
    stats::cor(dist[ok], gp[ok])
  }, numeric(1))
  fit <- stats::lm.fit(cbind(1, dist[ok]), resp[ok])
  out <- tibble::tibble(
    stat = if (stat == "fst") "fst/(1-fst)" else stat, slope = fit$coefficients[[2]],
    intercept = fit$coefficients[[1]], mantel_r = r_obs,
    p_value = (1 + sum(perm >= r_obs)) / (nperm + 1), n_pairs = sum(ok), nperm = nperm
  )
  rows <- which(lt, arr.ind = TRUE)
  aug <- tibble::tibble(pop1 = pops[rows[, 2]], pop2 = pops[rows[, 1]],
                        distance = dmat[lt], response = resp,
                        .fitted = fit$coefficients[[1]] + fit$coefficients[[2]] * dist)
  new_pop_result(out, "ibd", meta = list(augment = aug, log_distance = log_distance),
                 required = "slope")
}

# ---- bottleneck tests -------------------------------------------------------

# Expected number of alleles under the infinite alleles model.
ewens_k <- function(theta, n) sum(theta / (theta + seq_len(n) - 1))

theta_for_k <- function(k, n) {
  if (k <= 1) {
    return(1e-6)
  }
  stats::uniroot(function(th) ewens_k(th, n) - k, c(1e-8, 1e6), tol = 1e-10)$root
}

# Allele counts of n genes from a Hoppe urn (infinite alleles model).
hoppe_counts <- function(n, theta) {
  counts <- integer(0)
  for (i in seq_len(n)) {
    if (stats::runif(1) < theta / (theta + i - 1)) {
      counts <- c(counts, 1L)
    } else {
      j <- sample.int(length(counts), 1, prob = counts)
      counts[j] <- counts[j] + 1L
    }
  }
  counts
}

# Allele states of n genes under a stepwise or two-phase mutation model.
coalescent_states <- function(n, theta, p_single, var_multi) {
  q <- if (p_single < 1) (sqrt(1 + 4 * var_multi) - 1) / (2 * var_multi) else 1
  tips <- as.list(seq_len(n))
  state <- numeric(n)
  k <- n
  while (k > 1L) {
    t <- stats::rexp(1, k * (k - 1) / 2)
    nmut <- stats::rpois(k, theta / 2 * t)
    for (j in which(nmut > 0)) {
      steps <- ifelse(stats::runif(nmut[j]) < p_single, 1, stats::rgeom(nmut[j], q) + 1)
      state[tips[[j]]] <- state[tips[[j]]] + sum(steps * sample(c(-1, 1), nmut[j], TRUE))
    }
    pr <- sample.int(k, 2)
    tips[[pr[1]]] <- c(tips[[pr[1]]], tips[[pr[2]]])
    tips[[pr[2]]] <- NULL
    k <- k - 1L
  }
  state
}

het_from_counts <- function(counts, n) {
  n / (n - 1) * (1 - sum((counts / n)^2))
}

heq_sim <- function(n, k, model, nsim, p_single, var_multi) {
  if (model == "iam") {
    theta <- theta_for_k(k, n)
    sim1 <- function(th) hoppe_counts(n, th)
  } else {
    ps <- if (model == "smm") 1 else p_single
    sim1 <- function(th) as.integer(table(coalescent_states(n, th, ps, var_multi)))
    # Tune theta so that the mean number of alleles matches k.
    lo <- 1e-3
    hi <- 1e3
    for (it in seq_len(25)) {
      mid <- sqrt(lo * hi)
      kbar <- mean(vapply(seq_len(40), function(i) length(sim1(mid)), numeric(1)))
      if (kbar < k) lo <- mid else hi <- mid
    }
    theta <- sqrt(lo * hi)
  }
  out <- numeric(0)
  tries <- 0L
  while (length(out) < nsim && tries < 100L * nsim) {
    counts <- sim1(theta)
    tries <- tries + 1L
    if (length(counts) == k) out <- c(out, het_from_counts(counts, n))
  }
  out
}

#' Heterozygosity-excess bottleneck tests
#'
#' `pop_bottleneck()` tests for a recent reduction in effective population
#' size with the heterozygosity-excess method of Cornuet and Luikart
#' (1996). After a bottleneck, rare alleles are lost faster than
#' heterozygosity, so the observed expected heterozygosity \eqn{H_e}
#' exceeds \eqn{H_{eq}}, the heterozygosity expected at mutation-drift
#' equilibrium given the observed number of alleles. \eqn{H_{eq}} is
#' simulated for each locus under the infinite alleles model (`"iam"`,
#' exact sampling from the Ewens distribution, conditional on the number
#' of alleles), the stepwise mutation model (`"smm"`) or the two-phase
#' model (`"tpm"`; Di Rienzo et al., 1994), the last two by coalescent
#' simulation. Excess across loci is tested with a one-tailed Wilcoxon
#' signed-rank test, as recommended by Piry et al. (1999), and the
#' mode-shift indicator of Luikart et al. (1998) is reported.
#'
#' @param g A [pop_genotypes()].
#' @param model `"iam"`, `"smm"` or `"tpm"`.
#' @param nsim Number of simulations per locus.
#' @param p_single Proportion of single-step mutations (TPM).
#' @param var_multi Variance of multi-step mutation sizes (TPM).
#'
#' @return A `<pop_result>` with one row per population and columns `pop`,
#'   `model`, `n_loci`, `n_excess`, `expected_excess`, `p_wilcoxon` and
#'   `mode_shift`. [augment()][augment.pop_result] gives per-locus `he`,
#'   `heq_mean`, `heq_sd` and `p_excess`.
#' @references Cornuet, J. M. and Luikart, G. (1996). Description and power
#'   analysis of two tests for detecting recent population bottlenecks from
#'   allele frequency data. *Genetics*, 144, 2001-2014.
#'   \doi{10.1093/genetics/144.4.2001}
#'
#'   Luikart, G., Allendorf, F. W., Cornuet, J. M. and Sherwin, W. B.
#'   (1998). Distortion of allele frequency distributions provides a test
#'   for recent population bottlenecks. *Journal of Heredity*, 89, 238-247.
#'   \doi{10.1093/jhered/89.3.238}
#'
#'   Piry, S., Luikart, G. and Cornuet, J. M. (1999). BOTTLENECK: a
#'   computer program for detecting recent reductions in the effective
#'   population size using allele frequency data. *Journal of Heredity*,
#'   90, 502-503. \doi{10.1093/jhered/90.4.502}
#' @family population genetics
#' @export
#' @examples
#' set.seed(1)
#' g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
#' bt <- pop_bottleneck(dplyr::filter(g, colony == "P17"), nsim = 200)
#' bt
pop_bottleneck <- function(g, model = c("iam", "smm", "tpm"), nsim = 1000, p_single = 0.9,
                           var_multi = 12) {
  check_genotypes(g)
  model <- rlang::arg_match(model)
  check_whole_number(nsim, min = 50)
  check_probability(p_single)
  check_positive_number(var_multi)
  gl <- geno_long(g)
  tab <- allele_table(gl)
  per <- lapply(split(tab, list(tab$pop, tab$locus), drop = TRUE, sep = "\r"), function(d) {
    n <- d$n_genes[1]
    k <- nrow(d)
    he <- het_from_counts(d$count, n)
    if (k < 2L || k >= n) {
      return(NULL)
    }
    sims <- heq_sim(n, k, model, nsim, p_single, var_multi)
    tibble::tibble(pop = d$pop[1], locus = d$locus[1], n_genes = n, n_alleles = k, he = he,
                   heq_mean = mean(sims), heq_sd = stats::sd(sims),
                   p_excess = mean(sims >= he),
                   null_excess = mean(sims > mean(sims)))
  })
  per <- vctrs::vec_rbind(!!!Filter(Negate(is.null), per))
  rows <- lapply(split(per, per$pop), function(d) {
    diffs <- (d$he - d$heq_mean) / d$heq_sd
    diffs <- diffs[is.finite(diffs)]
    pw <- if (length(diffs) >= 2L) {
      suppressWarnings(stats::wilcox.test(diffs, alternative = "greater", exact = FALSE)$p.value)
    } else {
      NA_real_
    }
    fr <- tab[tab$pop == d$pop[1], , drop = FALSE]
    classes <- table(cut(fr$freq, seq(0, 1, by = 0.1), include.lowest = TRUE))
    tibble::tibble(
      pop = d$pop[1], model = model, n_loci = nrow(d), n_excess = sum(d$he > d$heq_mean),
      expected_excess = sum(d$null_excess), p_wilcoxon = pw,
      mode_shift = which.max(classes) != 1L
    )
  })
  out <- vctrs::vec_rbind(!!!rows)
  new_pop_result(out, "bottleneck", meta = list(augment = per), required = c("pop", "model"))
}
