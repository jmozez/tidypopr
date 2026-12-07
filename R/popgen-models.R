# Population genetics: allele frequencies, Hardy-Weinberg tests, diversity,
# F-statistics and differentiation, and pedigree inbreeding.

# Allele counts by population and locus from the internal long table.
allele_table <- function(gl) {
  alleles <- data.frame(pop = rep(gl$pop, 2), locus = rep(gl$locus, 2),
                        allele = c(gl$a1, gl$a2), stringsAsFactors = FALSE)
  tab <- stats::aggregate(list(count = rep(1, nrow(alleles))), alleles, sum)
  tot <- stats::aggregate(list(n_genes = tab$count), tab[c("pop", "locus")], sum)
  tab <- merge(tab, tot, by = c("pop", "locus"))
  tab$freq <- tab$count / tab$n_genes
  tab[order(tab$pop, tab$locus, allele_order(tab$allele)), , drop = FALSE]
}

allele_order <- function(a) {
  num <- suppressWarnings(as.numeric(a))
  if (!anyNA(num)) order(num) else order(a)
}

#' Allele frequencies
#'
#' `pop_allele_freq()` counts alleles in each population and locus.
#'
#' @param g A [pop_genotypes()].
#'
#' @return A tibble with columns `pop`, `locus`, `allele`, `count`,
#'   `n_genes` (twice the number of genotyped individuals) and `freq`.
#' @family population genetics
#' @export
#' @examples
#' g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
#' pop_allele_freq(g)
pop_allele_freq <- function(g) {
  check_genotypes(g)
  tab <- allele_table(geno_long(g))
  tibble::as_tibble(tab[c("pop", "locus", "allele", "count", "n_genes", "freq")],
                    .name_repair = "minimal")
}

# Log probability of a genotype configuration given allele counts, up to a
# constant: sum(-lfactorial(n_ij)) + H log 2.
geno_stat <- function(a1, a2) {
  lo <- pmin(a1, a2)
  hi <- pmax(a1, a2)
  counts <- table(paste(lo, hi, sep = "\r"))
  het <- sum(lo != hi)
  -sum(lfactorial(counts)) + het * log(2)
}

# Exact biallelic test (Wigginton et al., 2005).
hwe_exact_biallelic <- function(n_het, n_hom1, n_hom2) {
  n <- n_het + n_hom1 + n_hom2
  rare <- min(2 * n_hom1 + n_het, 2 * n_hom2 + n_het)
  if (rare == 0L) {
    return(1)
  }
  het_range <- seq(rare %% 2, rare, by = 2)
  logp <- vapply(het_range, function(h) {
    hom_r <- (rare - h) / 2
    hom_c <- n - h - hom_r
    lfactorial(n) - lfactorial(h) - lfactorial(hom_r) - lfactorial(hom_c) + h * log(2) +
      lfactorial(rare) + lfactorial(2 * n - rare) - lfactorial(2 * n)
  }, numeric(1))
  p <- exp(logp)
  obs <- p[het_range == n_het]
  min(1, sum(p[p <= obs * (1 + 1e-7)]))
}

# Rarefied allelic richness (El Mousadik and Petit, 1996).
rarefied_richness <- function(counts, g) {
  big_n <- sum(counts)
  if (g > big_n) {
    return(NA_real_)
  }
  sum(1 - exp(lchoose(big_n - counts, g) - lchoose(big_n, g)))
}

#' Genetic diversity within populations
#'
#' `pop_diversity()` summarises genetic diversity in each population:
#' the number of alleles, allelic richness rarefied to a common sample
#' size (El Mousadik and Petit, 1996), observed heterozygosity
#' \eqn{H_o}, unbiased expected heterozygosity
#' \eqn{H_e = \frac{2n}{2n - 1}(1 - \sum p_i^2)} (Nei, 1978) and the
#' inbreeding coefficient \eqn{F_{IS} = 1 - H_o/H_e}.
#'
#' @param g A [pop_genotypes()].
#' @param by_locus Return one row per population and locus (`TRUE`) or
#'   averages over loci for each population (`FALSE`).
#' @param rarefy Number of genes to rarefy allelic richness to. `NULL`
#'   uses the smallest number of genes typed at each locus in any
#'   population.
#'
#' @return A tibble with columns `pop`, (`locus`), `n`, `n_alleles`,
#'   `allelic_richness`, `ho`, `he` and `fis`.
#' @references El Mousadik, A. and Petit, R. J. (1996). High level of
#'   genetic differentiation for allelic richness among populations of the
#'   argan tree. *Theoretical and Applied Genetics*, 92, 832-839.
#'   \doi{10.1007/BF00221895}
#'
#'   Nei, M. (1978). Estimation of average heterozygosity and genetic
#'   distance from a small number of individuals. *Genetics*, 89, 583-590.
#'   \doi{10.1093/genetics/89.3.583}
#' @family population genetics
#' @export
#' @examples
#' g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
#' pop_diversity(g)
pop_diversity <- function(g, by_locus = FALSE, rarefy = NULL) {
  check_genotypes(g)
  gl <- geno_long(g)
  tab <- allele_table(gl)
  min_genes <- tapply(tab$n_genes, tab$locus, min)
  sp <- split(gl, list(gl$pop, gl$locus), drop = TRUE, sep = "\r")
  rows <- lapply(sp, function(d) {
    n <- nrow(d)
    counts <- table(c(d$a1, d$a2))
    freq <- counts / (2 * n)
    gr <- rarefy %||% min_genes[[d$locus[1]]]
    he <- if (n > 1L) 2 * n / (2 * n - 1) * (1 - sum(freq^2)) else NA_real_
    ho <- mean(d$a1 != d$a2)
    tibble::tibble(pop = d$pop[1], locus = d$locus[1], n = n, n_alleles = length(counts),
                   allelic_richness = rarefied_richness(as.numeric(counts), gr), ho = ho,
                   he = he, fis = if (isTRUE(he > 0)) 1 - ho / he else NA_real_)
  })
  out <- vctrs::vec_rbind(!!!rows)
  out <- out[order(out$pop, out$locus), , drop = FALSE]
  if (by_locus) {
    return(out)
  }
  summ <- lapply(split(out, out$pop), function(d) {
    tibble::tibble(pop = d$pop[1], n = mean(d$n), n_alleles = mean(d$n_alleles),
                   allelic_richness = mean(d$allelic_richness, na.rm = TRUE),
                   ho = mean(d$ho), he = mean(d$he, na.rm = TRUE),
                   fis = 1 - mean(d$ho) / mean(d$he, na.rm = TRUE))
  })
  vctrs::vec_rbind(!!!summ)
}

# Variance components and heterozygosity statistics for one locus.
locus_fstats <- function(d) {
  pops <- unique(d$pop)
  r <- length(pops)
  alleles <- sort(unique(c(d$a1, d$a2)))
  n_i <- vapply(pops, function(p) sum(d$pop == p), numeric(1))
  if (r < 2L || length(alleles) < 2L) {
    return(NULL)
  }
  p_ia <- vapply(alleles, function(a) {
    vapply(pops, function(p) {
      s <- d[d$pop == p, , drop = FALSE]
      (sum(s$a1 == a) + sum(s$a2 == a)) / (2 * nrow(s))
    }, numeric(1))
  }, numeric(r))
  p_ia <- matrix(p_ia, nrow = r)
  h_ia <- vapply(alleles, function(a) {
    vapply(pops, function(p) {
      s <- d[d$pop == p, , drop = FALSE]
      mean((s$a1 == a) != (s$a2 == a))
    }, numeric(1))
  }, numeric(r))
  h_ia <- matrix(h_ia, nrow = r)
  # Weir and Cockerham (1984).
  nbar <- sum(n_i) / r
  nc <- (r * nbar - sum(n_i^2) / (r * nbar)) / (r - 1)
  pbar <- colSums(n_i * p_ia) / (r * nbar)
  s2 <- colSums(n_i * sweep(p_ia, 2, pbar)^2) / ((r - 1) * nbar)
  hbar <- colSums(n_i * h_ia) / (r * nbar)
  pq <- pbar * (1 - pbar)
  a <- nbar / nc * (s2 - 1 / (nbar - 1) * (pq - (r - 1) / r * s2 - hbar / 4))
  b <- nbar / (nbar - 1) * (pq - (r - 1) / r * s2 - (2 * nbar - 1) / (4 * nbar) * hbar)
  cc <- hbar / 2
  # Nei and Chesser (1983) unbiased heterozygosities.
  nh <- r / sum(1 / n_i)
  ho <- mean(vapply(pops, function(p) {
    s <- d[d$pop == p, , drop = FALSE]
    mean(s$a1 != s$a2)
  }, numeric(1)))
  hs <- nh / (nh - 1) * (1 - mean(rowSums(p_ia^2)) - ho / (2 * nh))
  ht <- 1 - sum(colMeans(p_ia)^2) + hs / (r * nh) - ho / (2 * r * nh)
  list(a = sum(a), b = sum(b), c = sum(cc), hs = hs, ht = ht, k = r)
}

diff_from_h <- function(hs, ht, k) {
  gst <- (ht - hs) / ht
  c(gst = gst,
    gst_hedrick = k * (ht - hs) / ((k * ht - hs) * (1 - hs)),
    jost_d = (ht - hs) / (1 - hs) * k / (k - 1))
}

fstats_table <- function(gl) {
  loci <- unique(gl$locus)
  comps <- lapply(loci, function(l) locus_fstats(gl[gl$locus == l, , drop = FALSE]))
  keep <- !vapply(comps, is.null, logical(1))
  loci <- loci[keep]
  comps <- comps[keep]
  if (length(comps) == 0L) {
    return(NULL)
  }
  per <- lapply(seq_along(comps), function(i) {
    x <- comps[[i]]
    tot <- x$a + x$b + x$c
    dh <- diff_from_h(x$hs, x$ht, x$k)
    tibble::tibble(locus = loci[i], fst = x$a / tot, fit = 1 - x$c / tot,
                   fis = 1 - x$c / (x$b + x$c), gst = dh[["gst"]],
                   gst_hedrick = dh[["gst_hedrick"]], jost_d = dh[["jost_d"]], hs = x$hs,
                   ht = x$ht)
  })
  per <- vctrs::vec_rbind(!!!per)
  sa <- sum(vapply(comps, `[[`, numeric(1), "a"))
  sb <- sum(vapply(comps, `[[`, numeric(1), "b"))
  sc <- sum(vapply(comps, `[[`, numeric(1), "c"))
  hs <- mean(per$hs)
  ht <- mean(per$ht)
  k <- comps[[1]]$k
  dh <- diff_from_h(hs, ht, k)
  d_ok <- per$jost_d[is.finite(per$jost_d) & per$jost_d > 0]
  overall <- tibble::tibble(
    locus = "overall", fst = sa / (sa + sb + sc), fit = 1 - sc / (sa + sb + sc),
    fis = 1 - sc / (sb + sc), gst = dh[["gst"]], gst_hedrick = dh[["gst_hedrick"]],
    # Jost (2008): the harmonic mean of D over loci.
    jost_d = if (length(d_ok)) 1 / mean(1 / d_ok) else 0, hs = hs, ht = ht
  )
  vctrs::vec_rbind(per, overall)
}

#' F-statistics and genetic differentiation
#'
#' `pop_differentiation()` estimates hierarchical F-statistics with the
#' variance-component method of Weir and Cockerham (1984), giving
#' \eqn{F_{ST}} (\eqn{\theta}), \eqn{F_{IT}} and \eqn{F_{IS}} (\eqn{f}) for
#' each locus and over loci (as a ratio of summed components). It also
#' gives Nei's \eqn{G_{ST}}, Hedrick's standardised \eqn{G''_{ST}}
#' (Meirmans and Hedrick, 2011) and Jost's (2008) \eqn{D}, computed from
#' the unbiased heterozygosities of Nei and Chesser (1983). Overall
#' \eqn{D} is the harmonic mean over loci. Optional bootstrap
#' confidence intervals resample loci.
#'
#' @param g A [pop_genotypes()] with at least two populations.
#' @param nboot Number of bootstrap resamples over loci (0 for none).
#' @param level Confidence level for the bootstrap.
#'
#' @return A `<pop_result>` with one row per locus plus an `"overall"`
#'   row, and columns `locus`, `fst`, `fit`, `fis`, `gst`, `gst_hedrick`,
#'   `jost_d`, `hs` and `ht`. With `nboot > 0`, [glance()][glance.pop_result]
#'   gives bootstrap intervals for the overall values.
#' @references Weir, B. S. and Cockerham, C. C. (1984). Estimating
#'   F-statistics for the analysis of population structure. *Evolution*,
#'   38, 1358-1370. \doi{10.2307/2408641}
#'
#'   Nei, M. and Chesser, R. K. (1983). Estimation of fixation indices and
#'   gene diversities. *Annals of Human Genetics*, 47, 253-259.
#'   \doi{10.1111/j.1469-1809.1983.tb00993.x}
#'
#'   Jost, L. (2008). GST and its relatives do not measure
#'   differentiation. *Molecular Ecology*, 17, 4015-4026.
#'   \doi{10.1111/j.1365-294X.2008.03887.x}
#'
#'   Meirmans, P. G. and Hedrick, P. W. (2011). Assessing population
#'   structure: FST and related measures. *Molecular Ecology Resources*,
#'   11, 5-18. \doi{10.1111/j.1755-0998.2010.02927.x}
#' @family population genetics
#' @export
#' @examples
#' g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
#' pop_differentiation(g)
pop_differentiation <- function(g, nboot = 0, level = 0.95) {
  check_genotypes(g)
  check_whole_number(nboot, min = 0)
  check_level(level)
  gl <- geno_long(g)
  if (length(unique(gl$pop)) < 2L) cli::cli_abort("F-statistics need at least two populations.")
  out <- fstats_table(gl)
  meta <- list()
  if (nboot > 0L) {
    loci <- unique(gl$locus)
    by_locus <- split(gl, gl$locus)
    boots <- vapply(seq_len(nboot), function(b) {
      pick <- sample(loci, replace = TRUE)
      gb <- do.call(rbind, lapply(seq_along(pick), function(i) {
        d <- by_locus[[pick[i]]]
        d$locus <- paste0(d$locus, "_", i)
        d
      }))
      o <- fstats_table(gb)
      unlist(o[o$locus == "overall", c("fst", "fis", "gst_hedrick", "jost_d")])
    }, numeric(4))
    alpha <- (1 - level) / 2
    ov <- out[out$locus == "overall", , drop = FALSE]
    meta$glance <- tibble::tibble(
      statistic = c("fst", "fis", "gst_hedrick", "jost_d"),
      estimate = unlist(ov[c("fst", "fis", "gst_hedrick", "jost_d")]),
      conf.low = apply(boots, 1, stats::quantile, alpha, na.rm = TRUE),
      conf.high = apply(boots, 1, stats::quantile, 1 - alpha, na.rm = TRUE)
    )
  }
  new_pop_result(out, "fstats", meta = meta, required = c("locus", "fst"))
}

#' Pairwise differentiation between populations
#'
#' `pop_pairwise()` computes a differentiation statistic from
#' [pop_differentiation()] (multilocus) for every pair of populations.
#'
#' @param g A [pop_genotypes()].
#' @param stat `"fst"` (Weir and Cockerham's \eqn{\theta}), `"jost_d"`,
#'   `"gst_hedrick"` or `"gst"`.
#'
#' @return A `<pop_result>` with one row per pair and columns `pop1`,
#'   `pop2`, `stat` and `value`. `autoplot()` draws a heat map.
#' @inherit pop_differentiation references
#' @family population genetics
#' @export
#' @examples
#' g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
#' pw <- pop_pairwise(dplyr::filter(g, colony %in% c("P01", "P02", "P03", "P04")))
#' pw
pop_pairwise <- function(g, stat = c("fst", "jost_d", "gst_hedrick", "gst")) {
  check_genotypes(g)
  stat <- rlang::arg_match(stat)
  gl <- geno_long(g)
  pops <- sort(unique(gl$pop))
  if (length(pops) < 2L) cli::cli_abort("At least two populations are needed.")
  pairs <- utils::combn(pops, 2)
  vals <- apply(pairs, 2, function(pr) {
    o <- fstats_table(gl[gl$pop %in% pr, , drop = FALSE])
    if (is.null(o)) NA_real_ else o[[stat]][o$locus == "overall"]
  })
  out <- tibble::tibble(pop1 = pairs[1, ], pop2 = pairs[2, ], stat = stat, value = vals)
  new_pop_result(out, "pairwise", required = c("pop1", "pop2", "value"))
}

#' Pedigree inbreeding coefficients
#'
#' `pop_inbreeding()` computes Wright's inbreeding coefficient \eqn{F} of
#' every individual in a pedigree from the additive relationship matrix,
#' built with the tabular method (Henderson, 1976): \eqn{F_i = a_{ii} - 1}.
#' Founders (with unknown parents) have \eqn{F = 0}. Parents need not
#' appear before their offspring.
#'
#' @param .data A data frame with one row per individual.
#' @param id,sire,dam <[`tidy-select`][dplyr::dplyr_tidy_select]> Columns
#'   with the individual, its father and its mother. Unknown parents are
#'   `NA` or `"0"`.
#'
#' @return `.data` as a tibble with a new column `F`, plus `kinship`
#'   (the mean kinship of each individual with all others, a common
#'   measure for conservation breeding).
#' @references Henderson, C. R. (1976). A simple method for computing the
#'   inverse of a numerator relationship matrix used in prediction of
#'   breeding values. *Biometrics*, 32, 69-83. \doi{10.2307/2529339}
#'
#'   Wright, S. (1922). Coefficients of inbreeding and relationship.
#'   *American Naturalist*, 56, 330-338. \doi{10.1086/279872}
#' @family population genetics
#' @export
#' @examples
#' pop_inbreeding(pedigree_sim, id, sire, dam)
pop_inbreeding <- function(.data, id, sire, dam) {
  check_data_frame(.data)
  ids <- as.character(.data[[select_one(.data, {{ id }}, arg = "id")]])
  s <- as.character(.data[[select_one(.data, {{ sire }}, arg = "sire")]])
  d <- as.character(.data[[select_one(.data, {{ dam }}, arg = "dam")]])
  if (anyDuplicated(ids) || anyNA(ids)) cli::cli_abort("{.arg id} must be unique and complete.")
  s[s %in% c("0", "")] <- NA
  d[d %in% c("0", "")] <- NA
  extra <- setdiff(unique(c(s, d)), c(ids, NA))
  all_id <- c(extra, ids)
  sire_all <- c(rep(NA, length(extra)), s)
  dam_all <- c(rep(NA, length(extra)), d)
  # Order so that parents precede offspring.
  n <- length(all_id)
  gen <- rep(NA_integer_, n)
  si <- match(sire_all, all_id)
  di <- match(dam_all, all_id)
  for (iter in seq_len(n + 1L)) {
    ready <- is.na(gen) & (is.na(si) | !is.na(gen[si])) & (is.na(di) | !is.na(gen[di]))
    if (!any(ready)) break
    gen[ready] <- iter
  }
  if (anyNA(gen)) cli::cli_abort("The pedigree contains a loop (an individual is its own ancestor).")
  o <- order(gen)
  a <- matrix(0, n, n)
  for (k in seq_len(n)) {
    i <- o[k]
    p1 <- si[i]
    p2 <- di[i]
    prev <- o[seq_len(k - 1L)]
    for (j in prev) {
      v <- 0
      if (!is.na(p1)) v <- v + a[j, p1]
      if (!is.na(p2)) v <- v + a[j, p2]
      a[i, j] <- a[j, i] <- v / 2
    }
    a[i, i] <- 1 + if (!is.na(p1) && !is.na(p2)) a[p1, p2] / 2 else 0
  }
  idx <- match(ids, all_id)
  out <- tibble::as_tibble(.data)
  out$F <- diag(a)[idx] - 1
  kin <- a[idx, idx, drop = FALSE] / 2
  diag(kin) <- NA
  out$kinship <- rowMeans(kin, na.rm = TRUE)
  out
}
