#' Hardy-Weinberg equilibrium and heterozygosity
#'
#' For each locus (and group), counts the alleles, computes observed and
#' expected heterozygosity (Nei's 1978 unbiased estimator) and the
#' inbreeding coefficient `F_is`, and tests Hardy-Weinberg equilibrium:
#' exactly for two alleles (Wigginton et al. 2005), and by a Monte Carlo
#' permutation test of the probability of the genotypes given the allele
#' counts for more alleles (Guo and Thompson 1992).
#'
#' @param data A data frame with one row per individual and locus.
#' @param genotype Column of genotypes written as two alleles separated by
#'   `sep`, e.g. `"A/B"` or `"152/160"`; missing genotypes are `NA`.
#' @param locus Column naming the locus.
#' @param .by Optional grouping columns, usually the population.
#' @param sep Separator between the two alleles.
#' @param nsim Monte Carlo replicates for loci with more than two alleles.
#' @param seed Optional random seed.
#' @return A `pop_hwe` tibble with one row per group and locus: `n`
#'   genotyped individuals, `alleles`, observed (`Ho`) and expected (`He`)
#'   heterozygosity, `Fis`, the `p.value` and the `method` used.
#' @references
#' Nei M (1978). Estimation of average heterozygosity and genetic distance
#' from a small number of individuals. *Genetics* 89, 583-590.
#' \doi{10.1093/genetics/89.3.583}
#'
#' Wigginton JE, Cutler DJ, Abecasis GR (2005). A note on exact tests of
#' Hardy-Weinberg equilibrium. *American Journal of Human Genetics* 76,
#' 887-893. \doi{10.1086/429864}
#'
#' Guo SW, Thompson EA (1992). Performing the exact test of Hardy-Weinberg
#' proportion for multiple alleles. *Biometrics* 48, 361-372.
#' \doi{10.2307/2532296}
#' @examples
#' pop_hwe(reef_fish, genotype, locus, .by = reef, nsim = 500, seed = 1)
#' @export
pop_hwe <- function(data, genotype, locus, .by = NULL, sep = "/", nsim = 2000, seed = NULL) {
  check_df(data)
  gcol <- pop_col(data, rlang::enquo(genotype), "genotype")
  lcol <- pop_col(data, rlang::enquo(locus), "locus")
  by <- pop_by(data, rlang::enquo(.by))
  if (!is.null(seed)) {
    old <- if (exists(".Random.seed", globalenv())) get(".Random.seed", globalenv()) else NULL
    on.exit(if (!is.null(old)) assign(".Random.seed", old, globalenv()), add = TRUE)
    set.seed(seed)
  }
  out <- lapply(pop_split(data, c(by, lcol)), function(g) {
    al <- split_genotypes(g$data[[gcol]], sep)
    al <- al[stats::complete.cases(al), , drop = FALSE]
    n <- nrow(al)
    counts <- table(c(al[, 1], al[, 2]))
    p <- as.vector(counts) / (2 * n)
    ho <- mean(al[, 1] != al[, 2])
    he <- if (n > 1) 2 * n / (2 * n - 1) * (1 - sum(p^2)) else NA_real_
    test <- if (length(counts) < 2) {
      list(p = NA_real_, method = "monomorphic")
    } else if (length(counts) == 2) {
      list(p = hwe_exact(al, names(counts)), method = "exact")
    } else {
      list(p = hwe_mc(al, nsim), method = "monte carlo")
    }
    with_key(g$key, dplyr::bind_cols(tibble::tibble(
      n = n, alleles = length(counts), Ho = ho, He = he, Fis = 1 - ho / he,
      p.value = test$p, method = test$method
    )))
  })
  new_pop_tbl(dplyr::bind_rows(out), "pop_hwe", by = by)
}

split_genotypes <- function(g, sep) {
  g <- as.character(g)
  parts <- strsplit(g, sep, fixed = TRUE)
  bad <- !is.na(g) & lengths(parts) != 2
  if (any(bad)) {
    cli::cli_abort(
      "Genotypes must be two alleles separated by {.val {sep}}; for example {.val {g[bad][1]}} is not.",
      call = NULL
    )
  }
  m <- matrix(NA_character_, length(g), 2)
  ok <- !is.na(g)
  m[ok, ] <- do.call(rbind, parts[ok])
  m
}

# Exact test for two alleles (Wigginton et al. 2005): sum of the
# probabilities of heterozygote counts no more likely than the observed.
hwe_exact <- function(al, alleles) {
  n <- nrow(al)
  het <- sum(al[, 1] != al[, 2])
  na <- sum(al == alleles[1])
  rare <- min(na, 2 * n - na)
  hets <- seq(rare %% 2, rare, by = 2)
  # log P(het | allele counts) up to a constant
  lp <- vapply(hets, function(h) {
    hom_r <- (rare - h) / 2
    hom_c <- n - h - hom_r
    h * log(2) - lfactorial(h) - lfactorial(hom_r) - lfactorial(hom_c)
  }, numeric(1))
  pr <- exp(lp - max(lp))
  pr <- pr / sum(pr)
  obs <- pr[hets == het]
  min(1, sum(pr[pr <= obs * (1 + 1e-7)]))
}

# Monte Carlo test for many alleles: shuffle the alleles among individuals
# and compare the probability of the genotype table with the observed.
hwe_mc <- function(al, nsim) {
  n <- nrow(al)
  stat <- function(a1, a2) {
    gt <- paste(pmin(a1, a2), pmax(a1, a2))
    -sum(lfactorial(table(gt))) + sum(a1 != a2) * log(2)
  }
  obs <- stat(al[, 1], al[, 2])
  pool <- c(al[, 1], al[, 2])
  sims <- vapply(seq_len(nsim), function(i) {
    s <- sample(pool)
    stat(s[1:n], s[(n + 1):(2 * n)])
  }, numeric(1))
  (sum(sims <= obs + 1e-9) + 1) / (nsim + 1)
}

#' F-statistics (Weir and Cockerham 1984)
#'
#' Estimates `Fst` (\eqn{\theta}), `Fis` (\eqn{f}) and `Fit` (\eqn{F})
#' for each locus and over all loci (as ratios of summed variance
#' components) with Weir and Cockerham's (1984) estimators, which correct
#' for the number of populations and their sample sizes. Confidence limits
#' for the multilocus values come from bootstrapping over loci, and
#' `pairwise = TRUE` gives `Fst` between every pair of populations.
#'
#' @inheritParams pop_hwe
#' @param pop Column naming the population.
#' @param nboot Bootstrap replicates over loci (0 for none).
#' @param level Confidence level.
#' @param pairwise If `TRUE`, return pairwise `Fst` instead.
#' @return A `pop_fst` tibble with one row per locus and a row `"all"` for
#'   the multilocus estimates, or with pairwise values: `pop1`, `pop2` and
#'   `Fst`.
#' @references Weir BS, Cockerham CC (1984). Estimating F-statistics for
#'   the analysis of population structure. *Evolution* 38, 1358-1370.
#'   \doi{10.2307/2408641}
#' @examples
#' pop_fst(reef_fish, genotype, locus, reef, nboot = 200, seed = 1)
#' pop_fst(reef_fish, genotype, locus, reef, pairwise = TRUE)
#' @export
pop_fst <- function(data, genotype, locus, pop, sep = "/", nboot = 0, level = 0.95,
                    pairwise = FALSE, seed = NULL) {
  check_df(data)
  check_prob(level, "level")
  gcol <- pop_col(data, rlang::enquo(genotype), "genotype")
  lcol <- pop_col(data, rlang::enquo(locus), "locus")
  pcol <- pop_col(data, rlang::enquo(pop), "pop")
  pops <- sort(unique(as.character(data[[pcol]])))
  if (length(pops) < 2) cli::cli_abort("Need at least two populations.", call = NULL)
  if (pairwise) {
    pr <- utils::combn(pops, 2)
    res <- apply(pr, 2, function(x) {
      d <- data[as.character(data[[pcol]]) %in% x, ]
      comp <- wc_components(d, gcol, lcol, pcol, sep)
      sum(comp$a) / sum(comp$a + comp$b + comp$c)
    })
    return(new_pop_tbl(tibble::tibble(pop1 = pr[1, ], pop2 = pr[2, ], Fst = res), "pop_fst"))
  }
  comp <- wc_components(data, gcol, lcol, pcol, sep)
  per <- dplyr::summarise(comp, a = sum(.data$a), b = sum(.data$b), c = sum(.data$c), .by = "locus")
  f3 <- function(a, b, c) {
    c(Fst = sum(a) / sum(a + b + c), Fit = 1 - sum(c) / sum(a + b + c), Fis = 1 - sum(c) / sum(b + c))
  }
  loc <- tibble::tibble(locus = as.character(per$locus),
    Fst = per$a / (per$a + per$b + per$c), Fit = 1 - per$c / (per$a + per$b + per$c), Fis = 1 - per$c / (per$b + per$c))
  all <- f3(per$a, per$b, per$c)
  tot <- tibble::tibble(locus = "all", Fst = all[["Fst"]], Fit = all[["Fit"]], Fis = all[["Fis"]])
  if (nboot > 0) {
    if (!is.null(seed)) {
      old <- if (exists(".Random.seed", globalenv())) get(".Random.seed", globalenv()) else NULL
      on.exit(if (!is.null(old)) assign(".Random.seed", old, globalenv()), add = TRUE)
      set.seed(seed)
    }
    bs <- replicate(nboot, {
      i <- sample.int(nrow(per), replace = TRUE)
      f3(per$a[i], per$b[i], per$c[i])
    })
    a <- (1 - level) / 2
    q <- apply(bs, 1, stats::quantile, c(a, 1 - a), na.rm = TRUE, names = FALSE)
    tot$Fst_low <- q[1, "Fst"]
    tot$Fst_high <- q[2, "Fst"]
  }
  new_pop_tbl(dplyr::bind_rows(loc, tot), "pop_fst")
}

# Variance components a, b, c of Weir and Cockerham (1984) for each allele
# at each locus.
wc_components <- function(data, gcol, lcol, pcol, sep) {
  out <- list()
  for (l in unique(data[[lcol]])) {
    d <- data[data[[lcol]] == l, ]
    al <- split_genotypes(d[[gcol]], sep)
    ok <- stats::complete.cases(al)
    al <- al[ok, , drop = FALSE]
    pp <- as.character(d[[pcol]])[ok]
    pops <- unique(pp)
    r <- length(pops)
    ni <- vapply(pops, function(x) sum(pp == x), numeric(1))
    nbar <- mean(ni)
    nc <- (r * nbar - sum(ni^2) / (r * nbar)) / (r - 1)
    for (u in sort(unique(c(al)))) {
      pi <- vapply(pops, function(x) {
        i <- pp == x
        sum(al[i, ] == u) / (2 * sum(i))
      }, numeric(1))
      hi <- vapply(pops, function(x) {
        i <- pp == x
        mean((al[i, 1] == u) != (al[i, 2] == u))
      }, numeric(1))
      pbar <- sum(ni * pi) / (r * nbar)
      s2 <- sum(ni * (pi - pbar)^2) / ((r - 1) * nbar)
      hbar <- sum(ni * hi) / (r * nbar)
      a <- nbar / nc * (s2 - (pbar * (1 - pbar) - (r - 1) / r * s2 - hbar / 4) / (nbar - 1))
      b <- nbar / (nbar - 1) * (pbar * (1 - pbar) - (r - 1) / r * s2 - (2 * nbar - 1) / (4 * nbar) * hbar)
      out[[length(out) + 1]] <- tibble::tibble(locus = l, allele = u, a = a, b = b, c = hbar / 2)
    }
  }
  dplyr::bind_rows(out)
}
