g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)

test_that("pop_genotypes() keeps its class", {
  expect_true(is_pop_genotypes(g))
  expect_s3_class(dplyr::filter(g, locus == "fca8"), "pop_genotypes")
  af <- pop_allele_freq(g)
  sums <- tapply(af$freq, interaction(af$pop, af$locus, drop = TRUE), sum)
  expect_equal(as.numeric(sums), rep(1, length(sums)), tolerance = 1e-8)
})

test_that("genotype tibbles can be passed to the Hardy-Weinberg test", {
  d <- dplyr::filter(nancy_cats, colony == "P01")
  d$genotype <- paste(d$allele1, d$allele2, sep = "/")
  d <- d[!is.na(d$allele1), ]
  h <- pop_hwe(d, genotype, locus, nsim = 200, seed = 1)
  expect_true(all(h$p.value >= 0 & h$p.value <= 1))
})

test_that("diversity and F-statistics agree with published nancycats values", {
  dv <- pop_diversity(g)
  expect_equal(nrow(dv), 17)
  expect_true(all(dv$he >= 0 & dv$he <= 1))
  fs <- pop_differentiation(g)
  ov <- fs[fs$locus == "overall", ]
  # Weir and Cockerham Fst for nancycats is about 0.085 (hierfstat).
  expect_equal(ov$fst, 0.085, tolerance = 0.05)
  expect_true(ov$jost_d > ov$fst)
  pw <- pop_pairwise(dplyr::filter(g, colony %in% c("P01", "P02", "P03")))
  expect_s3_class(pw, "tbl_df")
})

test_that("pedigree inbreeding matches known coefficients", {
  inb <- pop_inbreeding(pedigree_sim, id, sire, dam)
  expect_equal(inb$F, inb$true_F)
  expect_equal(inb$F[inb$id == "G"], 0.25)
  expect_equal(inb$F[inb$id == "J"], 0.375)
})

test_that("Ne estimators follow textbook formulas", {
  expect_equal(pop_ne_sex_ratio(c(5, 50), c(95, 50)), c(19, 100))
  expect_equal(pop_ne_harmonic(c(1000, 20, 1000, 1000)), 4 / (3 / 1000 + 1 / 20))
  expect_equal(pop_fixation_prob(100, 0), 1 / 200)
  gs <- pop_genotypes(ne_sim, ind, locus, allele1, allele2, pop = sample)
  tmp <- pop_ne_temporal(gs, generations = 10)
  expect_true(tmp$ne > 0)
  ld <- pop_ne_ld(gs)
  expect_equal(nrow(ld), 2)
})

test_that("Wright-Fisher simulation conserves bounds", {
  set.seed(1)
  wf <- pop_wright_fisher(ne = 50, generations = 50, p0 = 0.5, nsim = 5)
  expect_true(all(wf$p >= 0 & wf$p <= 1))
  expect_s3_class(autoplot(wf), "ggplot")
})

test_that("isolation by distance and bottleneck tests run", {
  set.seed(1)
  pw <- pop_pairwise(g)
  ibd <- pop_ibd(pw, nancy_coords, colony, x, y, nperm = 49)
  expect_s3_class(ibd, "pop_result")
  bt <- pop_bottleneck(dplyr::filter(g, colony == "P17"), nsim = 50)
  expect_s3_class(bt, "pop_result")
})

test_that("eco-evolutionary critical rate is positive", {
  kc <- pop_critical_rate(r0 = 0.5, h2 = c(0.1, 0.3), var_p = 1, omega2 = 10)
  expect_true(all(kc > 0))
  expect_length(kc, 2)
  expect_lt(kc[1], kc[2])
  expect_equal(pop_critical_rate(r0 = 0, h2 = 0.5, var_p = 1, omega2 = 10), 0)
  set.seed(2)
  sim <- pop_eco_evo_sim(generations = 10, nsim = 2)
  expect_true(all(sim$n >= 0))
})
