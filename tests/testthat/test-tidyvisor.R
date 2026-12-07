test_that("pop_advise() recommends an analysis for each question", {
  for (q in c("population_growth", "matrix_model", "viability", "abundance", "mark_recapture", "population_genetics")) {
    a <- pop_advise(grizzly, q)
    expect_s3_class(a, "pop_advice")
    expect_gt(nrow(a$advice), 1)
  }
  expect_error(pop_advise(1:3), "data frame")
  expect_message(print(pop_advise(grizzly, "viability")), "tidyvisor")
})

test_that("pop_interpret() explains every result", {
  fert <- teasel * 0
  fert[, "flowering"] <- teasel[, "flowering"]
  res <- list(
    pop_growth(cultures, day, count, .by = culture),
    pop_matrix(teasel, fertility = fert),
    pop_pva(grizzly, year, count, threshold = 20, horizon = 100, nboot = 50, seed = 1),
    pop_cjs(dipper, history = ch, model = c("constant", "phi_time")),
    pop_hwe(reef_fish, genotype, locus, .by = reef, nsim = 100, seed = 1),
    pop_fst(reef_fish, genotype, locus, reef),
    pop_fst(reef_fish, genotype, locus, reef, pairwise = TRUE)
  )
  for (r in res) {
    i <- pop_interpret(r)
    expect_s3_class(i, "pop_interpretation")
    expect_true(length(i$sections) >= 2)
  }
  expect_match(pop_interpret(res[[2]])$sections$`Matrix model`[1], "lambda = 2.33")
  expect_error(pop_interpret(1), "cannot explain")
  expect_message(print(pop_interpret(res[[3]])), "what the results show")
})
