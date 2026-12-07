test_that("pop_growth_fit() fits every growth model to the lynx series", {
  fits <- pop_growth_fit(lynx_hudson, year, trappings,
                         model = c("exponential", "logistic", "gompertz",
                                   "theta_logistic", "ricker", "beverton_holt"))
  expect_s3_class(fits, "pop_result")
  expect_true(is_pop_result(fits))
  td <- tidy(fits)
  expect_true(all(c("exponential", "ricker", "theta_logistic") %in% td$model))
  expect_true(all(is.finite(td$estimate)))
  gl <- glance(fits)
  expect_equal(nrow(gl), 1)
  expect_equal(gl$aicc, min(fits$aicc))
  expect_equal(sum(fits$weight), 1, tolerance = 1e-8)
  aug <- augment(fits)
  expect_s3_class(aug, "tbl_df")
  expect_gt(nrow(aug), 0)
})

test_that("pop_growth_fit() recovers simulated Ricker parameters", {
  set.seed(10)
  sim <- pop_growth_sim("ricker", n0 = 20, years = 200, r = 0.8, K = 500, sigma = 0.05)
  expect_s3_class(sim, "tbl_df")
  fit <- pop_growth_fit(sim, time, n, model = "ricker")
  td <- tidy(fit)
  expect_equal(td$estimate[td$term == "r"], 0.8, tolerance = 0.15)
  expect_equal(td$estimate[td$term == "K"], 500, tolerance = 0.05)
})

test_that("deterministic simulations behave as expected", {
  sim <- pop_growth_sim("logistic", n0 = 10, years = 100, r = 0.5, K = 100)
  expect_equal(utils::tail(sim$n, 1), 100, tolerance = 1e-3)
  ex <- pop_growth_sim("exponential", n0 = 10, years = 5, r = log(2))
  expect_equal(ex$n[ex$time == 5], 320, tolerance = 1e-6)
})

test_that("density dependence and state-space fits run", {
  set.seed(4)
  dd <- pop_density_test(lynx_hudson, year, trappings, form = "gompertz", nboot = 49)
  expect_s3_class(dd, "pop_result")
  expect_true(all(dd$p_value >= 0 & dd$p_value <= 1))
  ss <- pop_gompertz_ss(lynx_hudson, year, trappings)
  expect_s3_class(ss, "pop_result")
  expect_true(all(is.finite(tidy(ss)$estimate)))
})
