test_that("pop_lincoln() matches FSA's Chapman estimate", {
  skip_if_not_installed("FSA")
  m <- pop_lincoln(200, 150, 30)
  ref <- summary(FSA::mrClosed(M = 200, n = 150, m = 30, method = "Chapman"), incl.SE = TRUE)
  expect_equal(m$N, unname(ref[1, "N"]), tolerance = 1e-3)
  expect_equal(m$std.error, unname(ref[1, "SE"]), tolerance = 1e-3)
  expect_error(pop_lincoln(10, 10, 20), "cannot exceed")
})

test_that("pop_cjs() matches marked on the dipper data", {
  skip_if_not_installed("marked")
  fit <- pop_cjs(dipper, history = ch, model = c("constant", "time"))
  g <- glance(fit)
  expect_equal(-2 * g$loglik[1], 666.8377, tolerance = 1e-6)
  expect_equal(-2 * g$loglik[2], 656.9502, tolerance = 1e-6)
  const <- fit[fit$model == "constant", ]
  # marked::crm() with control = list(reltol = 1e-14) gives 0.5602430, 0.9025835
  expect_equal(const$estimate, c(0.5602430, 0.9025835), tolerance = 1e-6)
  expect_equal(const$std.error, c(0.02513211, 0.0285769), tolerance = 1e-3)
  expect_true("phi x p" %in% fit$parameter)
})

test_that("pop_cjs() takes long data and checks input", {
  ch <- c("1101", "1011", "0110", "1111", "1000", "0111")
  long <- do.call(rbind, lapply(seq_along(ch), function(i) {
    o <- which(strsplit(ch[i], "")[[1]] == "1")
    data.frame(id = i, occ = o)
  }))
  a <- pop_cjs(long, id = id, occasion = occ)
  b <- pop_cjs(data.frame(h = ch), history = h)
  expect_equal(a$estimate, b$estimate)
  expect_error(pop_cjs(data.frame(h = c("12", "10")), history = h), "0 and 1")
  expect_s3_class(autoplot(b), "ggplot")
})
