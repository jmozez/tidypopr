test_that("pop_schnabel() matches the Schnabel formula", {
  caught <- c(10, 27, 17, 7, 1, 5, 6, 15, 9, 18, 16, 5, 7, 19)
  recap <- c(0, 0, 0, 0, 0, 1, 2, 1, 5, 5, 4, 2, 2, 3)
  marked <- cumsum(c(0, utils::head(caught - recap, -1)))
  est <- pop_schnabel(tibble::tibble(caught = caught, recaptured = recap), caught, recaptured)
  expect_equal(est$N[est$method == "schnabel"], sum(caught * marked) / (sum(recap) + 1))
  expect_true("schumacher_eschmeyer" %in% est$method)
})

test_that("pop_capture() keeps its class", {
  caps <- pop_capture(dipper, ch)
  expect_true(is_pop_capture(caps))
  expect_s3_class(dplyr::filter(caps, sex == "Female"), "pop_capture")
  expect_error(pop_capture(tibble::tibble(ch = c("01", "1x")), ch))
})

test_that("closed population models and Jolly-Seber run", {
  hares <- pop_capture(snowshoe_hares, ch)
  m <- pop_closed(hares, model = c("M0", "Mt", "Mb", "Mh2"))
  expect_equal(nrow(m), 4)
  expect_true(all(m$N >= m$n_seen))
  set.seed(1)
  js <- pop_jolly_seber(pop_capture(dipper, ch), nboot = 5)
  expect_s3_class(js, "pop_result")
  expect_true(all(js$phi[!is.na(js$phi)] > 0 & js$phi[!is.na(js$phi)] < 1))
  rd <- pop_robust_design(pop_capture(robust_sim, ch), primary = rep(1:5, each = 4))
  expect_s3_class(rd, "pop_result")
})

test_that("pop_distance() estimates a positive density", {
  d <- pop_distance(line_transects, distance, effort = 5000, truncation = 40)
  expect_s3_class(d, "pop_result")
  num <- d[vapply(d, is.numeric, logical(1))]
  expect_true(all(unlist(num) >= 0, na.rm = TRUE))
})
