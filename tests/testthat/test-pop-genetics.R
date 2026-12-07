test_that("pop_hwe() exact test matches HardyWeinberg", {
  skip_if_not_installed("HardyWeinberg")
  g <- c(rep("A/A", 20), rep("A/B", 10), rep("B/B", 10))
  mine <- pop_hwe(data.frame(locus = "L1", g = g), g, locus)
  ref <- HardyWeinberg::HWExact(c(AA = 20, AB = 10, BB = 10), verbose = FALSE)$pval
  expect_equal(mine$p.value, ref, tolerance = 1e-10)
  expect_equal(mine$Ho, 10 / 40)
  expect_equal(mine$method, "exact")
})

test_that("pop_hwe() handles many alleles, groups and bad input", {
  h <- pop_hwe(reef_fish, genotype, locus, .by = reef, nsim = 200, seed = 1)
  expect_equal(nrow(h), 48)
  expect_true(all(h$p.value > 0 & h$p.value <= 1))
  expect_error(pop_hwe(data.frame(locus = "L", g = "A-B"), g, locus), "two alleles")
})

test_that("pop_fst() matches hierfstat's Weir and Cockerham estimates", {
  skip_if_not_installed("hierfstat")
  w <- tidyr_wide(reef_fish)
  ref <- hierfstat::wc(w)
  mine <- pop_fst(reef_fish, genotype, locus, reef)
  expect_equal(mine$Fst[mine$locus == "all"], ref$FST, tolerance = 1e-10)
  expect_equal(mine$Fis[mine$locus == "all"], ref$FIS, tolerance = 1e-10)
  expect_equal(mine$Fst[mine$locus != "all"], unname(ref$per.loc$FST), tolerance = 1e-10)
  pw <- pop_fst(reef_fish, genotype, locus, reef, pairwise = TRUE)
  refpw <- hierfstat::pairwise.WCfst(w)
  expect_equal(pw$Fst[1], refpw[1, 2], tolerance = 1e-8)
  b <- pop_fst(reef_fish, genotype, locus, reef, nboot = 50, seed = 1)
  expect_true(b$Fst_low[b$locus == "all"] < b$Fst[b$locus == "all"])
})
