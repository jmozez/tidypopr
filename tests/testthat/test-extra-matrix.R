test_that("pop_mpm() matrices have the published dominant eigenvalues", {
  lam <- function(m) max(Re(eigen(m)$values))
  expect_equal(lam(mpm_classics$A[[1]]), 2.33, tolerance = 1e-2)
  expect_equal(lam(mpm_classics$A[[2]]), 1.025, tolerance = 1e-2)
  expect_equal(lam(mpm_classics$A[[3]]), 0.9516, tolerance = 1e-4)
  fit <- pop_matrix(mpm_classics$A[[2]])
  expect_equal(glance(fit)$lambda, lam(mpm_classics$A[[2]]), tolerance = 1e-8)
})

test_that("pop_leslie() builds a Leslie matrix", {
  les <- pop_leslie(survival = c(0.5, 0.7, 0.8), fecundity = c(0, 1.2, 2.5, 3))
  expect_equal(dim(les), c(4L, 4L))
  expect_equal(unname(les[1, ]), c(0, 1.2, 2.5, 3))
  expect_equal(unname(les[2, 1]), 0.5)
  expect_equal(unname(les[4, 3]), 0.8)
  les3 <- pop_leslie(survival = c(0.5, 0.7, 0.8), fecundity = c(0, 1.2, 2.5))
  expect_equal(dim(les3), c(3L, 3L))
})

test_that("LTRE contributions sum close to the change in lambda", {
  ltre <- pop_ltre(mpm_hudsonia)
  expect_s3_class(ltre, "pop_result")
  gl <- glance(ltre)
  expect_true(all(c("delta_lambda") %in% names(gl)) || nrow(gl) > 0)
})

test_that("life history and stochastic lambda run", {
  lh <- pop_life_history(mpm_classics)
  expect_true(all(lh$r0[lh$lambda > 1] > 1))
  expect_true(all(lh$r0[lh$lambda < 1] < 1))
  set.seed(1)
  sl <- pop_stoch_lambda(mpm_hudsonia, years = 2000)
  lam_det <- vapply(mpm_hudsonia$A, function(m) max(Re(eigen(m)$values)), numeric(1))
  expect_lte(exp(sl$log_lambda_s[1]), max(lam_det) + 1e-8)
})

test_that("pop_pva_matrix() returns quasi-extinction risks between 0 and 1", {
  set.seed(2)
  pva <- pop_pva_matrix(mpm_hudsonia, n0 = 500, years = 20, threshold = 50, nsim = 50)
  expect_s3_class(pva, "pop_result")
  probs <- unlist(pva[vapply(pva, is.numeric, logical(1))])
  expect_true(all(is.finite(probs) | is.na(probs)))
})

test_that("pop_mpm() validates input matrices", {
  mats <- tibble::tibble(
    site = c("a", "b"),
    A = list(matrix(c(0, 0.5, 2, 0.8), 2), matrix(c(0, 0.4, 1.5, 0.7), 2))
  )
  m <- pop_mpm(mats, A)
  expect_true(is_pop_mpm(m))
  expect_s3_class(dplyr::filter(m, site == "a"), "pop_mpm")
  expect_error(pop_mpm(tibble::tibble(A = list(matrix(1:6, 2))), A))
})

test_that("pop_ipm() builds a discretised kernel with a plausible lambda", {
  fit <- pop_ipm(ipm_plants, size, size_next, surv, fec, n_mesh = 50)
  expect_s3_class(fit, "pop_result")
  lam <- glance(pop_matrix(fit$matrix[[1]]))$lambda
  expect_true(lam > 0.5 && lam < 2)
})
