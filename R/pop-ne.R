# Effective population size: temporal, linkage disequilibrium and
# demographic methods.

#' Temporal estimates of effective population size
#'
#' `pop_ne_temporal()` estimates the effective population size from the
#' change in allele frequencies between two samples taken `generations`
#' apart (the temporal method; Nei and Tajima, 1981; Waples, 1989). The
#' standardised variance in allele frequency \eqn{F} is computed with one
#' of three estimators:
#' * `"jorde_ryman"`: \eqn{F_s'} of Jorde and Ryman (2007), which is the
#'   least biased when rare alleles are present;
#' * `"nei_tajima"`: \eqn{F_c} of Nei and Tajima (1981);
#' * `"pollak"`: \eqn{F_k} of Pollak (1983).
#'
#' For \eqn{F_c} and \eqn{F_k} the sampling correction of Waples (1989) is
#' applied, \eqn{N_e = t / [2(F - 1/(2S_0) - 1/(2S_t))]}, where \eqn{S} are
#' harmonic mean sample sizes (individuals). With `census` given, the
#' correction for sampling without replacement before reproduction
#' (sampling plan I) adds \eqn{1/N}. Confidence intervals use the
#' chi-squared approximation of Waples (1989) with
#' \eqn{n' = \sum_l (K_l - 1)} degrees of freedom.
#'
#' @param g A [pop_genotypes()] in which `pop` identifies the samples.
#' @param from,to The values of `pop` for the earlier and later samples.
#'   Default to the first two in sorted order.
#' @param generations Number of generations between the samples.
#' @param method `"jorde_ryman"`, `"nei_tajima"` or `"pollak"`.
#' @param census Optional census size, for sampling plan I.
#' @param level Confidence level.
#'
#' @return A `<pop_result>` with one row and columns `method`, `f`
#'   (standardised variance), `ne`, `conf.low`, `conf.high`, `s0`, `st`,
#'   `n_loci`, `n_alleles` and `df`. A negative bias-corrected \eqn{F}
#'   gives an infinite \eqn{N_e}.
#' @references Nei, M. and Tajima, F. (1981). Genetic drift and estimation
#'   of effective population size. *Genetics*, 98, 625-640.
#'   \doi{10.1093/genetics/98.3.625}
#'
#'   Waples, R. S. (1989). A generalized approach for estimating effective
#'   population size from temporal changes in allele frequency. *Genetics*,
#'   121, 379-391. \doi{10.1093/genetics/121.2.379}
#'
#'   Jorde, P. E. and Ryman, N. (2007). Unbiased estimator for genetic
#'   drift and effective population size. *Genetics*, 177, 927-935.
#'   \doi{10.1534/genetics.107.075481}
#' @family effective population size
#' @export
#' @examples
#' g <- pop_genotypes(ne_sim, ind, locus, allele1, allele2, pop = sample)
#' pop_ne_temporal(g, generations = 10)
pop_ne_temporal <- function(g, from = NULL, to = NULL, generations,
                            method = c("jorde_ryman", "nei_tajima", "pollak"),
                            census = NULL, level = 0.95) {
  check_genotypes(g)
  method <- rlang::arg_match(method)
  check_positive_number(generations)
  check_level(level)
  gl <- geno_long(g)
  pops <- sort(unique(gl$pop))
  from <- from %||% pops[1]
  to <- to %||% pops[2]
  if (!all(c(from, to) %in% pops) || identical(from, to)) {
    cli::cli_abort("{.arg from} and {.arg to} must be two different samples.")
  }
  tab <- allele_table(gl[gl$pop %in% c(from, to), , drop = FALSE])
  loci <- unique(tab$locus)
  per <- lapply(loci, function(l) {
    t0 <- tab[tab$locus == l & tab$pop == from, , drop = FALSE]
    t1 <- tab[tab$locus == l & tab$pop == to, , drop = FALSE]
    al <- union(t0$allele, t1$allele)
    x <- t0$freq[match(al, t0$allele)]
    y <- t1$freq[match(al, t1$allele)]
    x[is.na(x)] <- 0
    y[is.na(y)] <- 0
    k <- length(al)
    if (k < 2L || nrow(t0) == 0L || nrow(t1) == 0L) {
      return(NULL)
    }
    z <- (x + y) / 2
    list(k = k, s0 = t0$n_genes[1] / 2, st = t1$n_genes[1] / 2,
         fc = sum((x - y)^2 / (z - x * y)) / (k - 1),
         fk = sum((x - y)^2 / z) / (k - 1),
         num = sum((x - y)^2), den = sum(z * (1 - z)))
  })
  per <- Filter(Negate(is.null), per)
  if (length(per) == 0L) cli::cli_abort("No polymorphic loci are shared by the samples.")
  kk <- vapply(per, `[[`, numeric(1), "k")
  w <- kk - 1
  s0 <- 1 / mean(1 / vapply(per, `[[`, numeric(1), "s0"))
  st <- 1 / mean(1 / vapply(per, `[[`, numeric(1), "st"))
  df <- sum(w)
  plan1 <- if (is.null(census)) 0 else 1 / census
  if (method == "jorde_ryman") {
    fs <- sum(vapply(per, `[[`, numeric(1), "num")) / sum(vapply(per, `[[`, numeric(1), "den"))
    ntilde <- 2 / (1 / s0 + 1 / st)
    f_adj_fun <- function(f) {
      (f * (1 - 1 / (4 * ntilde)) - 1 / ntilde) / ((1 + f / 4) * (1 - 1 / (2 * st))) + plan1
    }
    f_raw <- fs
  } else {
    f_raw <- sum(w * vapply(per, `[[`, numeric(1), if (method == "nei_tajima") "fc" else "fk")) /
      sum(w)
    f_adj_fun <- function(f) f - 1 / (2 * s0) - 1 / (2 * st) + plan1
  }
  ne_fun <- function(f) {
    fa <- f_adj_fun(f)
    ifelse(fa > 0, generations / (2 * fa), Inf)
  }
  alpha <- 1 - level
  f_low <- df * f_raw / stats::qchisq(1 - alpha / 2, df)
  f_high <- df * f_raw / stats::qchisq(alpha / 2, df)
  out <- tibble::tibble(
    method = method, f = f_raw, ne = ne_fun(f_raw), conf.low = ne_fun(f_high),
    conf.high = ne_fun(f_low), s0 = s0, st = st, n_loci = length(per),
    n_alleles = sum(kk), df = df
  )
  new_pop_result(out, "ne_temporal", required = "ne")
}

#' Linkage disequilibrium estimates of effective population size
#'
#' `pop_ne_ld()` estimates the contemporary effective population size of
#' each population from linkage disequilibrium among unlinked loci (Hill,
#' 1981), with the bias correction of Waples (2006) and Waples and Do
#' (2008) used in LDNe. For each pair of loci the squared composite
#' correlation \eqn{r^2} (Burrows' \eqn{\Delta}, which needs no phase
#' information) is averaged over alleles with frequency at least `pcrit`,
#' weighting by \eqn{(1 - p_a)(1 - p_b)} so that multi-allelic pairs
#' contribute \eqn{(K_1 - 1)(K_2 - 1)} independent comparisons. The
#' expected \eqn{r^2} from sampling, \eqn{E(r^2_{sample})}, is removed and
#' \deqn{\hat N_e = \frac{1/3 + \sqrt{1/9 - 2.76\, r'^2}}{2 r'^2}}
#' for harmonic mean sample sizes \eqn{S \ge 30} (with the matching
#' small-sample formula below 30). Parametric confidence intervals use a
#' chi-squared distribution with the number of independent comparisons
#' as degrees of freedom, which can be too narrow when many loci are
#' physically linked.
#'
#' @param g A [pop_genotypes()].
#' @param pcrit Minimum allele frequency used.
#' @param level Confidence level.
#'
#' @return A `<pop_result>` with one row per population and columns
#'   `pop`, `s` (harmonic mean sample size), `r2`, `r2_expected`, `ne`,
#'   `conf.low`, `conf.high`, `n_pairs` and `df`. A non-positive
#'   corrected \eqn{r^2} gives an infinite \eqn{N_e}.
#' @references Hill, W. G. (1981). Estimation of effective population size
#'   from data on linkage disequilibrium. *Genetical Research*, 38,
#'   209-216. \doi{10.1017/S0016672300020553}
#'
#'   Waples, R. S. (2006). A bias correction for estimates of effective
#'   population size based on linkage disequilibrium at unlinked gene loci.
#'   *Conservation Genetics*, 7, 167-184. \doi{10.1007/s10592-005-9100-y}
#'
#'   Waples, R. S. and Do, C. (2008). LDNE: a program for estimating
#'   effective population size from data on linkage disequilibrium.
#'   *Molecular Ecology Resources*, 8, 753-756.
#'   \doi{10.1111/j.1755-0998.2007.02061.x}
#' @family effective population size
#' @export
#' @examples
#' g <- pop_genotypes(ne_sim, ind, locus, allele1, allele2, pop = sample)
#' pop_ne_ld(g)
pop_ne_ld <- function(g, pcrit = 0.05, level = 0.95) {
  check_genotypes(g)
  check_probability(pcrit)
  check_level(level)
  gl <- geno_long(g)
  rows <- lapply(split(gl, gl$pop), function(d) {
    loci <- unique(d$locus)
    inds <- unique(d$ind)
    dos <- lapply(loci, function(l) {
      s <- d[d$locus == l, , drop = FALSE]
      al <- table(c(s$a1, s$a2))
      fr <- al / sum(al)
      keep <- names(fr)[fr >= pcrit]
      if (length(keep) < 2L) {
        return(NULL)
      }
      m <- matrix(NA_real_, length(inds), length(keep), dimnames = list(inds, keep))
      ii <- match(s$ind, inds)
      for (a in keep) m[ii, a] <- (s$a1 == a) + (s$a2 == a)
      list(m = m, p = as.numeric(fr[keep]), k = length(keep))
    })
    names(dos) <- loci
    dos <- Filter(Negate(is.null), dos)
    if (length(dos) < 2L) {
      return(tibble::tibble(pop = d$pop[1], s = NA_real_, r2 = NA_real_,
                            r2_expected = NA_real_, ne = NA_real_, conf.low = NA_real_,
                            conf.high = NA_real_, n_pairs = 0L, df = 0))
    }
    pairs <- utils::combn(length(dos), 2)
    stats_pair <- apply(pairs, 2, function(pr) {
      l1 <- dos[[pr[1]]]
      l2 <- dos[[pr[2]]]
      both <- stats::complete.cases(l1$m) & stats::complete.cases(l2$m)
      sn <- sum(both)
      if (sn < 3L) {
        return(c(NA, NA, NA))
      }
      r <- suppressWarnings(stats::cor(l1$m[both, , drop = FALSE], l2$m[both, , drop = FALSE]))
      r[!is.finite(r)] <- 0
      wts <- outer(1 - l1$p, 1 - l2$p)
      dfp <- (l1$k - 1) * (l2$k - 1)
      c(sum(r^2 * wts) / dfp, dfp, sn)
    })
    ok <- is.finite(stats_pair[1, ])
    r2v <- stats_pair[1, ok]
    dfv <- stats_pair[2, ok]
    sv <- stats_pair[3, ok]
    r2 <- sum(r2v * dfv) / sum(dfv)
    s <- 1 / mean(1 / sv)
    e_r2 <- if (s >= 30) 1 / s + 3.19 / s^2 else 0.0018 + 0.907 / s + 4.44 / s^2
    ne_fun <- function(rr) {
      rp <- rr - e_r2
      if (rp <= 0) {
        return(Inf)
      }
      if (s >= 30) {
        disc <- 1 / 9 - 2.76 * rp
        if (disc < 0) return(1 / (6 * rp))
        (1 / 3 + sqrt(disc)) / (2 * rp)
      } else {
        disc <- 0.308^2 - 2.08 * rp
        if (disc < 0) return(0.308 / (2 * rp))
        (0.308 + sqrt(disc)) / (2 * rp)
      }
    }
    df <- sum(dfv)
    alpha <- 1 - level
    tibble::tibble(
      pop = d$pop[1], s = s, r2 = r2, r2_expected = e_r2, ne = ne_fun(r2),
      conf.low = ne_fun(df * r2 / stats::qchisq(alpha / 2, df)),
      conf.high = ne_fun(df * r2 / stats::qchisq(1 - alpha / 2, df)),
      n_pairs = sum(ok), df = df
    )
  })
  out <- vctrs::vec_rbind(!!!rows)
  new_pop_result(out, "ne_ld", required = c("pop", "ne"))
}

#' Demographic effective population size
#'
#' Vectorised formulas for the effective size of an idealised population,
#' for use inside `dplyr::mutate()` and `dplyr::summarise()`:
#' * `pop_ne_sex_ratio()`: unequal sex ratio,
#'   \eqn{N_e = 4 N_m N_f / (N_m + N_f)} (Wright, 1931);
#' * `pop_ne_harmonic()`: fluctuating population size, the harmonic mean
#'   of the census sizes over generations;
#' * `pop_ne_variance()`: variance in lifetime family size \eqn{V_k} in a
#'   population of constant size \eqn{N},
#'   \eqn{N_e = (4N - 2)/(V_k + 2)} (Crow and Kimura, 1970).
#'
#' @param males,females Numbers of breeding males and females.
#' @param n Census sizes (one per generation for `pop_ne_harmonic()`).
#' @param vk Variance in lifetime number of offspring.
#'
#' @return A numeric vector (a single number for `pop_ne_harmonic()`).
#' @references Wright, S. (1931). Evolution in Mendelian populations.
#'   *Genetics*, 16, 97-159. \doi{10.1093/genetics/16.2.97}
#'
#'   Crow, J. F. and Kimura, M. (1970). *An Introduction to Population
#'   Genetics Theory*. Harper and Row, New York.
#' @family effective population size
#' @export
#' @examples
#' pop_ne_sex_ratio(males = c(5, 50), females = c(95, 50))
#' pop_ne_harmonic(c(1000, 20, 1000, 1000))
#' pop_ne_variance(n = 100, vk = c(2, 6))
pop_ne_sex_ratio <- function(males, females) {
  if (!is.numeric(males) || !is.numeric(females)) {
    cli::cli_abort("{.arg males} and {.arg females} must be numeric.")
  }
  out <- 4 * males * females / (males + females)
  out[(males + females) == 0] <- 0
  out
}

#' @rdname pop_ne_sex_ratio
#' @export
pop_ne_harmonic <- function(n) {
  if (!is.numeric(n) || any(n <= 0, na.rm = TRUE)) {
    cli::cli_abort("{.arg n} must be positive numbers.")
  }
  1 / mean(1 / n, na.rm = TRUE)
}

#' @rdname pop_ne_sex_ratio
#' @export
pop_ne_variance <- function(n, vk) {
  if (!is.numeric(n) || !is.numeric(vk) || any(vk < 0, na.rm = TRUE)) {
    cli::cli_abort("{.arg n} must be numeric and {.arg vk} non-negative.")
  }
  (4 * n - 2) / (vk + 2)
}
