test_that("pop_pva() reproduces Morris and Doak's grizzly analysis and popbio", {
  skip_if_not_installed("popbio")
  r <- pop_pva(grizzly, year, count, threshold = 20, horizon = 50, nboot = 0)
  g <- glance(r)
  expect_equal(g$mu, 0.02134, tolerance = 1e-3)
  expect_equal(g$sigma2, 0.01305, tolerance = 1e-3)
  mine <- stats::approx(r$time, r$prob, xout = 1:50)$y
  expect_equal(mine, popbio::extCDF(g$mu, g$sigma2, 99, 20, 50), tolerance = 1e-10)
})

test_that("pop_pva() bootstraps and checks input", {
  r <- pop_pva(grizzly, year, count, threshold = 20, horizon = 100, nboot = 200, seed = 1)
  expect_true(all(r$conf.low <= r$prob + 1e-12 & r$prob <= r$conf.high + 1e-12))
  expect_s3_class(autoplot(r), "ggplot")
  expect_error(pop_pva(grizzly, year, count, threshold = 200), "below the current size")
  expect_error(pop_pva(grizzly[1:3, ], year, count, threshold = 20), "at least 5")
  z <- grizzly
  z$count[5] <- 0
  expect_error(pop_pva(z, year, count, threshold = 20), "positive")
})
