test_that("pop_growth() recovers the simulated logistic parameters", {
  fit <- pop_growth(cultures, day, count, model = "logistic", .by = culture)
  expect_equal(nrow(fit), 3)
  expect_true(all(fit$converged))
  truth_r <- c(0.6, 0.45, 0.8)
  truth_k <- c(400, 550, 300)
  expect_true(all(abs(fit$r - truth_r) / truth_r < 0.25))
  expect_true(all(abs(fit$K - truth_k) / truth_k < 0.2))
})

test_that("pop_growth() exponential matches a Poisson GLM", {
  d <- data.frame(t = 0:9, n = c(3, 5, 6, 10, 14, 22, 30, 45, 70, 96))
  fit <- pop_growth(d, t, n, model = "exponential")
  glm_fit <- stats::glm(n ~ t, family = stats::poisson(), data = d)
  expect_equal(fit$r, unname(stats::coef(glm_fit)[2]), tolerance = 1e-5)
  expect_equal(fit$aic, stats::AIC(glm_fit), tolerance = 1e-5)
  expect_equal(fit$doubling_time, log(2) / fit$r)
})

test_that("pop_growth() methods and checks", {
  fit <- pop_growth(cultures, day, count, .by = culture)
  expect_equal(nrow(fit), 9)
  expect_equal(nrow(glance(fit)), 3)
  expect_equal(nrow(augment(fit)), 9 * 21)
  expect_s3_class(autoplot(fit), "ggplot")
  expect_error(pop_growth(data.frame(t = 1:3, n = 1:3), t, n), "at least 4")
  expect_error(pop_growth(data.frame(t = 1:5, n = -1:3), t, n), "non-negative")
})
