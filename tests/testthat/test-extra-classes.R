test_that("pop_result keeps its class through dplyr verbs", {
  fit <- pop_growth_fit(lynx_hudson, year, trappings, model = c("ricker", "gompertz"))
  expect_s3_class(dplyr::filter(fit, model == "ricker"), "pop_result")
  expect_s3_class(dplyr::arrange(fit, model), "pop_result")
  expect_s3_class(fit[1, ], "pop_result")
  x <- new_pop_result(tibble::tibble(id = 1:2), "custom", required = "id")
  expect_true(is_pop_result(x))
  expect_false(inherits(dplyr::select(x, -id), "pop_result"))
  expect_output(print(x), "pop_result")
})

test_that("autoplot returns ggplot objects", {
  fit <- pop_growth_fit(lynx_hudson, year, trappings, model = "ricker")
  expect_s3_class(autoplot(fit), "ggplot")
  expect_s3_class(autoplot(mpm_classics[1:2, ]), "ggplot")
})
