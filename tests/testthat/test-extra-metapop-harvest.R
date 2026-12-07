test_that("pop_levins() gives rates and the Levins equilibrium", {
  lv <- pop_levins(metapop_sim, patch, year, occupied)
  expect_equal(lv$p_star_levins, 1 - lv$extinction / lv$colonisation, tolerance = 1e-8)
  expect_true(lv$extinction > 0 && lv$extinction < 1)
})

test_that("incidence function model fits and simulates", {
  set.seed(1)
  fit <- pop_ifm(dplyr::filter(metapop_sim, year == 10), x, y, area, occupied)
  expect_s3_class(fit, "pop_result")
  aug <- augment(fit)
  expect_true(all(aug$.fitted >= 0 & aug$.fitted <= 1))
  sims <- pop_ifm_sim(fit, years = 10, nsim = 5)
  expect_s3_class(sims, "tbl_df")
  cap <- pop_metapop_capacity(dplyr::filter(metapop_sim, year == 1), x, y, area, alpha = 1)
  expect_true(all(cap$capacity > 0))
})

test_that("pop_msy() matches the logistic result rK/4", {
  m <- pop_msy(model = "logistic", r = 0.4, K = 1000)
  expect_equal(m$msy, 100)
  expect_equal(m$b_msy, 500, tolerance = 1e-6)
})

test_that("harvest simulations and surplus production run", {
  set.seed(3)
  h <- pop_harvest_sim("logistic", r = 0.5, K = 1000, strategy = "constant_escapement",
                       level = 500, years = 20, nsim = 5)
  expect_true(all(h$n >= 0))
  sp <- pop_surplus_production(fishery_sim, year, catch, cpue)
  expect_s3_class(sp, "pop_result")
  expect_s3_class(autoplot(sp), "ggplot")
})
