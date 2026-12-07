fert <- teasel * 0
fert[, "flowering"] <- teasel[, "flowering"]

test_that("pop_matrix() matches popbio's eigen-analysis", {
  skip_if_not_installed("popbio")
  fit <- pop_matrix(teasel, fertility = fert)
  ref <- popbio::eigen.analysis(teasel)
  expect_equal(glance(fit)$lambda, ref$lambda1, tolerance = 1e-10)
  expect_equal(fit$stable, unname(ref$stable.stage), tolerance = 1e-10)
  expect_equal(fit$reproductive, unname(ref$repro.value), tolerance = 1e-8)
  expect_equal(unname(attr(fit, "elasticity")), unname(ref$elasticities), tolerance = 1e-10)
  expect_equal(glance(fit)$R0, popbio::net.reproductive.rate(teasel, r = 1:6, c = 6), tolerance = 1e-10)
  expect_equal(glance(fit)$generation_time, popbio::generation.time(teasel, r = 1:6, c = 6), tolerance = 1e-10)
})

test_that("pop_matrix() takes a data frame and checks input", {
  d <- data.frame(from = c("juv", "adult", "adult"), to = c("adult", "juv", "adult"), value = c(0.3, 2, 0.8))
  fit <- pop_matrix(d, fertility = NULL)
  expect_equal(nrow(fit), 2)
  expect_equal(sum(pop_sensitivity(fit)$elasticity), 1)
  expect_error(pop_matrix(matrix(1:6, 2)), "square")
  expect_error(pop_matrix(matrix(c(-1, 1, 1, 1), 2)), "non-negative")
  expect_s3_class(autoplot(fit), "ggplot")
})

test_that("pop_project() matches lambda and popbio's stochastic growth rate", {
  skip_if_not_installed("popbio")
  p <- pop_project(teasel, n0 = c(100, 0, 0, 0, 0, 0), time = 60)
  tot <- dplyr::summarise(p, n = sum(n), .by = time)
  expect_equal(tot$n[61] / tot$n[60], glance(pop_matrix(teasel))$lambda, tolerance = 1e-6)
  s <- pop_project(list(teasel, teasel * 0.9), n0 = c(100, 0, 0, 0, 0, 0), time = 200, nsim = 100, seed = 1)
  ref <- popbio::stoch.growth.rate(list(teasel, teasel * 0.9), verbose = FALSE)$approx
  expect_equal(glance(s)$log_lambda_s, ref, tolerance = 0.01)
  expect_s3_class(autoplot(s), "ggplot")
  expect_error(pop_project(teasel, n0 = 1:3), "6 stages")
})
