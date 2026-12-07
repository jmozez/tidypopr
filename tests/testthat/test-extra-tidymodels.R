test_that("recipe steps add the expected columns", {
  rec <- recipes::recipe(trappings ~ ., data = lynx_hudson) |>
    step_pop_density_lags(trappings, lags = 1:2) |>
    recipes::prep()
  baked <- recipes::bake(rec, new_data = NULL)
  expect_gt(ncol(baked), ncol(lynx_hudson))
  expect_s3_class(tidy(rec, number = 1), "tbl_df")
  rec2 <- recipes::recipe(trappings ~ year, data = lynx_hudson) |>
    step_pop_growth_rate(trappings) |>
    recipes::prep()
  expect_gt(ncol(recipes::bake(rec2, new_data = NULL)), 2)
  snap <- dplyr::filter(metapop_sim, year == 10)
  rec3 <- recipes::recipe(occupied ~ x + y + area, data = snap) |>
    step_pop_connectivity(x, y, occupied = "occupied", area = "area") |>
    recipes::prep()
  expect_equal(nrow(recipes::bake(rec3, new_data = NULL)), nrow(snap))
})

test_that("rsample helpers keep blocks and populations together", {
  folds <- pop_time_block_cv(lynx_hudson, year, v = 5, gap = 2)
  expect_equal(nrow(folds), 5)
  a <- rsample::assessment(folds$splits[[1]])$year
  an <- rsample::analysis(folds$splits[[1]])$year
  expect_length(intersect(a, an), 0)
  lpo <- pop_leave_pop_out(nancy_cats, colony)
  expect_equal(nrow(lpo), length(unique(nancy_cats$colony)))
  expect_length(unique(rsample::assessment(lpo$splits[[1]])$colony), 1)
})

test_that("yardstick metrics behave", {
  counts <- tibble::tibble(observed = c(10, 50, 200, 800), predicted = c(10, 50, 200, 800))
  expect_equal(median_sym_accuracy(counts, observed, predicted)$.estimate, 0)
  expect_equal(sym_signed_bias(counts, observed, predicted)$.estimate, 0)
  expect_gt(median_sym_accuracy_vec(c(1, 2, 4), c(2, 4, 8)), 0)
  expect_gt(sym_signed_bias_vec(c(1, 2, 4), c(2, 4, 8)), 0)
})

test_that("the stock-recruit parsnip model fits and predicts", {
  spec <- pop_stock_recruit(engine = "ricker")
  fitted <- parsnip::fit(spec, recruits ~ spawners, data = salmon_sim)
  pr <- predict(fitted, new_data = data.frame(spawners = c(100, 500)))
  expect_equal(nrow(pr), 2)
  expect_true(all(pr$.pred > 0))
  bh <- pop_stock_recruit_fit(recruits ~ spawners, salmon_sim, model = "beverton_holt")
  expect_s3_class(tidy(bh), "tbl_df")
  expect_s3_class(glance(bh), "tbl_df")
})
