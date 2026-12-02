# nolint start: line_length_linter. Advice strings read better unbroken.
#' Statistical advice and interpretation for population analyses
#'
#' `pop_advise()` advises before the analysis: which method answers the
#' question, what to check first and the code to run. `pop_interpret()`
#' explains a result in plain sentences, says what to do next, and how to
#' report it in a paper.
#'
#' With the tidyvisor package installed, `tidyvisor::tidyvisor()` hands
#' population data and results to these functions, so the same statistical
#' advisor covers every package of the family. tidypopr does not need
#' tidyvisor.
#'
#' Questions:
#' * `"population_growth"`: how fast is the population growing, and is it levelling off?
#' * `"matrix_model"`: growth rate and which life stages matter most (matrix models)
#' * `"viability"`: the risk of decline below a threshold
#' * `"abundance"`: how many animals (mark-recapture)
#' * `"mark_recapture"`: survival from capture histories
#' * `"population_genetics"`: Hardy-Weinberg, diversity and population structure
#'
#' @param x A data frame (to be advised) or a tidypopr result (to be
#'   interpreted).
#' @param question What is asked (see above).
#' @param ... Not used.
#' @return A `pop_advice` or a `pop_interpretation` object, printed as
#'   sentences.
#' @examples
#' pop_advise(grizzly, "viability")
#' pop_interpret(pop_pva(grizzly, year, count, threshold = 20, horizon = 100, seed = 1))
#' @export
pop_advise <- function(x, question = c("population_growth", "matrix_model", "viability", "abundance", "mark_recapture", "population_genetics"), ...) {
  question <- rlang::arg_match(question)
  if (!is.data.frame(x) && !is.matrix(x)) cli::cli_abort("{.arg x} must be a data frame or a projection matrix.")
  ck <- new.env()
  ck$rows <- list(pop_check("Rows", nrow(x)))
  add <- function(check, value, meaning = "") ck$rows[[length(ck$rows) + 1]] <- pop_check(check, value, meaning)
  if (is.data.frame(x)) {
    num <- vapply(x, is.numeric, logical(1))
    if (question %in% c("population_growth", "viability") && any(num)) {
      cnt <- x[[names(x)[num][length(which(num))]]]
      add("Counts in the last numeric column", length(cnt[!is.na(cnt)]), if (sum(!is.na(cnt)) < 10) "fewer than 10 counts: growth and its variance are poorly estimated" else "")
      if (any(cnt == 0, na.rm = TRUE)) add("Zero counts", sum(cnt == 0, na.rm = TRUE), "the log growth rate is undefined at zero: viability analysis needs positive counts")
    }
  }
  step <- function(s, rec, why, code = "") tibble::tibble(step = s, recommendation = rec, reason = why, code = code)
  adv <- switch(question,
    population_growth = rbind(
      step("Model", "Fit exponential, logistic and Gompertz curves and compare them by AIC", "Exponential growth has no ceiling; logistic and Gompertz level off at a carrying capacity K, with symmetric and asymmetric approaches.", "fits <- pop_growth(data, time, count)"),
      step("Check", "Overdispersion", "Counts usually vary more than a Poisson allows; the standard errors are inflated by the dispersion, and above about 4 the AIC comparison is approximate (use QAIC).", "glance(fits); augment(fits)"),
      step("Plot", "Observed counts with the fitted curves", "", "autoplot(fits)")
    ),
    matrix_model = rbind(
      step("Build", "A projection matrix whose columns are the stages now and rows the stages next year", "State the census (pre- or post-breeding) and how each rate was estimated.", "fit <- pop_matrix(A, fertility = F)"),
      step("Analyse", "Growth rate, stable stage distribution, reproductive value and elasticities", "Elasticities say which vital rate changes lambda most in proportion: the target for management.", "glance(fit); pop_sensitivity(fit)"),
      step("Vary", "Stochastic projection with matrices from good and bad years", "The stochastic growth rate is below the mean matrix's lambda when years vary.", "pop_project(list(A_good, A_bad), n0, time = 100)")
    ),
    viability = rbind(
      step("Estimate", "Mean and variance of the yearly log growth rate", "The diffusion approximation (Dennis et al. 1991) needs at least 10 to 15 counts of the same part of the population.", "risk <- pop_pva(data, year, count, threshold = 20, horizon = 100)"),
      step("Report", "The risk of quasi-extinction with its confidence band", "The band is wide with short series: report it, not just the best estimate.", "autoplot(risk)"),
      step("Check", "Density dependence and observation error", "Both bias the variance: compare with a state-space model when counts are survey estimates.", "")
    ),
    abundance = rbind(
      step("Design", "Mark, release, wait for mixing, recapture", "The population must be closed and marks neither lost nor affecting capture.", ""),
      step("Estimate", "Chapman's form of the Lincoln-Petersen estimator", "Less biased than Lincoln-Petersen when recaptures are few; aim for at least 7 recaptures.", "pop_lincoln(marked, caught, recaptured)")
    ),
    mark_recapture = rbind(
      step("Model", "Cormack-Jolly-Seber models with constant or time-varying survival and recapture", "Apparent survival includes permanent emigration.", "cjs <- pop_cjs(data, history = ch, model = c(\"constant\", \"phi_time\", \"p_time\", \"time\"))"),
      step("Select", "Compare by AICc and check goodness of fit", "Test for transience and trap dependence (U-CARE or R2ucare) before trusting the standard errors.", "glance(cjs)"),
      step("Plot", "Estimates with intervals by interval", "", "autoplot(cjs)")
    ),
    population_genetics = rbind(
      step("Check", "Hardy-Weinberg equilibrium and heterozygosity for each locus in each population", "Deficits of heterozygotes at one locus suggest null alleles; at all loci, inbreeding or a Wahlund effect. Correct for multiple tests.", "hwe <- pop_hwe(data, genotype, locus, .by = pop)"),
      step("Structure", "Weir and Cockerham's Fst over loci, with a bootstrap interval, and pairwise", "Weir and Cockerham's estimator corrects for sample size and the number of populations.", "pop_fst(data, genotype, locus, pop, nboot = 1000)\npop_fst(data, genotype, locus, pop, pairwise = TRUE)")
    )
  )
  structure(list(question = question, checks = do.call(rbind, ck$rows), advice = adv), class = "pop_advice")
}

pop_check <- function(check, value, meaning = "") tibble::tibble(check = check, value = as.character(value), meaning = meaning)

#' @export
print.pop_advice <- function(x, ...) {
  cli::cli_h1(paste("tidyvisor:", x$question))
  cli::cli_h2("What the data show")
  for (i in seq_len(nrow(x$checks))) {
    r <- x$checks[i, ]
    note <- if (nzchar(r$meaning)) paste0(" - ", r$meaning) else ""
    cli::cli_bullets(c("*" = gsub("([{}])", "\\1\\1", paste0(r$check, ": ", r$value, note))))
  }
  cli::cli_h2("Recommended")
  for (i in seq_len(nrow(x$advice))) {
    r <- x$advice[i, ]
    cli::cli_text("{.strong {r$step}}: {r$recommendation}")
    if (nzchar(r$reason)) cli::cli_text("  {.emph {r$reason}}")
    if (nzchar(r$code)) cli::cli_code(strsplit(r$code, "\n")[[1]])
  }
  invisible(x)
}

#' @rdname pop_advise
#' @export
pop_interpret <- function(x, ...) UseMethod("pop_interpret")

#' @export
pop_interpret.default <- function(x, ...) {
  cli::cli_abort(c(
    "tidypopr cannot explain an object of class {.cls {class(x)}}.",
    i = "It explains {.fn pop_growth}, {.fn pop_matrix}, {.fn pop_pva}, {.fn pop_cjs}, {.fn pop_hwe} and {.fn pop_fst} results."
  ))
}

pnum <- function(x) {
  out <- sub("[.]$", "", trimws(formatC(signif(x, 3), digits = 3, format = "fg", flag = "#")))
  ifelse(abs(x) > 0 & abs(x) < 1e-4, "< 0.0001", out)
}
pop_methods <- function(what) sprintf("Methods: %s, and the software (R %s, tidypopr %s; citation(\"tidypopr\")).", what, paste(R.version$major, R.version$minor, sep = "."), as.character(utils::packageVersion("tidypopr")))

pop_interp <- function(sections, after = NULL, paper = NULL) {
  sections$`What to do next` <- after
  sections$`For the paper` <- paper
  structure(list(sections = Filter(Negate(is.null), sections)), class = "pop_interpretation")
}

#' @export
print.pop_interpretation <- function(x, ...) {
  cli::cli_h1("tidyvisor: what the results show")
  for (s in names(x$sections)) {
    cli::cli_h2(s)
    for (line in x$sections[[s]]) cli::cli_bullets(c("*" = gsub("([{}])", "\\1\\1", line)))
  }
  invisible(x)
}

#' @export
pop_interpret.pop_growth <- function(x, ...) {
  g <- glance(x)
  lines <- vapply(seq_len(nrow(g)), function(i) {
    lab <- if (ncol(g) > 6) paste0(paste(unlist(g[i, seq_len(ncol(g) - 6)]), collapse = " "), ": ") else ""
    k <- if (!is.na(g$K[i])) sprintf(", levelling off at K = %s", pnum(g$K[i])) else ""
    sprintf("%sthe %s model fits best (lowest AIC): r = %s per time unit%s.", lab, sub("gompertz", "Gompertz", g$best_model[i]), pnum(g$r[i]), k)
  }, character(1))
  close <- tidy(x)$delta_aic > 0 & tidy(x)$delta_aic < 2
  disp <- max(g$dispersion)
  lines <- c(lines,
    if (any(close)) "Some models are within 2 AIC units of the best: the data do not separate them; report both.",
    if (disp > 4) sprintf("The counts are overdispersed (dispersion up to %s): intervals are widened accordingly, and AIC differences should be read as QAIC.", pnum(disp))
  )
  pop_interp(list(Growth = lines),
    c("Plot the fits: autoplot(fits).", "Check the residuals for trends over time: augment(fits)."),
    c("Results: report r and K with 95% CIs and the AIC comparison.", pop_methods("the growth models, the Poisson likelihood with quasi-likelihood standard errors"))
  )
}

#' @export
pop_interpret.pop_matrix_fit <- function(x, ...) {
  g <- glance(x)
  e <- pop_sensitivity(x)
  lines <- c(
    sprintf("The population grows by a factor lambda = %s per time step (%s%% per step) once the stage structure is stable.", pnum(g$lambda), pnum(100 * (g$lambda - 1))),
    sprintf("The transition with the highest elasticity is %s to %s (%s): a 1%% change in it changes lambda by %s%%.", e$from[1], e$to[1], pnum(e$elasticity[1]), pnum(e$elasticity[1])),
    sprintf("The damping ratio is %s: %s.", pnum(g$damping_ratio), if (g$damping_ratio < 1.2) "convergence to the stable structure is slow, so transient dynamics matter" else "the population converges quickly to the stable structure"),
    if (!is.na(g$generation_time)) sprintf("Net reproductive rate R0 = %s; generation time %s time steps.", pnum(g$R0), pnum(g$generation_time))
  )
  pop_interp(list(`Matrix model` = lines),
    c("Elasticities assume proportional changes; check that the most elastic rate can realistically be changed by management.", "Add uncertainty: bootstrap the vital rates or project with matrices from good and bad years (pop_project)."),
    c("Results: give the matrix, lambda with a confidence interval, and the elasticities.", pop_methods("the life cycle, census timing and how each vital rate was estimated"))
  )
}

#' @export
pop_interpret.pop_pva <- function(x, ...) {
  g <- glance(x)
  lines <- c(
    sprintf("The log population size changes by mu = %s per year (95%% CI %s to %s), with variance sigma2 = %s.", pnum(g$mu), pnum(g$mu_low), pnum(g$mu_high), pnum(g$sigma2)),
    sprintf("The probability of falling to %s individuals within %s years is %s%s.", format(g$threshold), format(g$horizon), pnum(g$prob_horizon),
      if (!all(is.na(x$conf.high))) sprintf(" (95%% CI %s to %s)", pnum(x$conf.low[nrow(x)]), pnum(x$conf.high[nrow(x)])) else ""),
    if (g$mu_low < 0 && g$mu_high > 0) "The interval for mu includes zero: the data cannot tell whether the population is growing or declining.",
    if (g$counts < 15) sprintf("Only %d counts: the risk is uncertain; say so.", g$counts)
  )
  pop_interp(list(Viability = lines),
    c("Report the whole risk curve with its band, not one number: autoplot(risk).", "Check for density dependence and for observation error in the counts, which inflates sigma2."),
    c("Results: mu, sigma2 with CIs, and the risk of quasi-extinction at stated horizons.", pop_methods("the counts used, the quasi-extinction threshold and the diffusion approximation (Dennis et al. 1991)"))
  )
}

#' @export
pop_interpret.pop_cjs <- function(x, ...) {
  g <- glance(x)
  best <- g$model[which.min(g$aicc)]
  b <- tidy(x)[x$model == best, ]
  phi <- b[b$parameter == "phi", ]
  lines <- c(
    sprintf("The best model by AICc is %s (%d animals, %d occasions).", best, g$animals[1], g$occasions[1]),
    if (nrow(phi) == 1) sprintf("Apparent survival is %s per interval (95%% CI %s to %s).", pnum(phi$estimate), pnum(phi$conf.low), pnum(phi$conf.high))
    else sprintf("Apparent survival ranges from %s (%s) to %s (%s).", pnum(min(phi$estimate)), phi$interval[which.min(phi$estimate)], pnum(max(phi$estimate)), phi$interval[which.max(phi$estimate)]),
    if (sum(g$delta_aicc < 2) > 1) "More than one model is within 2 AICc units: average over models or report them all."
  )
  pop_interp(list(Survival = lines),
    c("Test goodness of fit (transience, trap dependence) before trusting the standard errors.", "Apparent survival includes permanent emigration: it is a lower bound for true survival."),
    c("Results: the model table (AICc, delta AICc, parameters) and the estimates with 95% CIs.", pop_methods("the Cormack-Jolly-Seber models compared and the goodness-of-fit tests"))
  )
}

#' @export
pop_interpret.pop_hwe <- function(x, ...) {
  m <- sum(!is.na(x$p.value))
  sig <- sum(x$p.value < 0.05 / max(m, 1), na.rm = TRUE)
  lines <- c(
    sprintf("%d tests of Hardy-Weinberg equilibrium; %d significant after Bonferroni correction (p < %s).", m, sig, pnum(0.05 / max(m, 1))),
    sprintf("Mean observed heterozygosity %s, expected %s; mean Fis %s.", pnum(mean(x$Ho, na.rm = TRUE)), pnum(mean(x$He, na.rm = TRUE)), pnum(mean(x$Fis, na.rm = TRUE))),
    if (mean(x$Fis, na.rm = TRUE) > 0.05) "Heterozygotes are fewer than expected on average: look for inbreeding, a Wahlund effect (mixed groups) or null alleles at particular loci."
  )
  pop_interp(list(`Hardy-Weinberg` = lines),
    c("Loci out of equilibrium in most populations may carry null alleles: check them before estimating structure.", "Estimate population structure: pop_fst()."),
    c("Results: a table of n, alleles, Ho, He, Fis and p for each locus and population.", pop_methods("the genotyping, the exact and Monte Carlo tests and the correction for multiple tests"))
  )
}

#' @export
pop_interpret.pop_fst <- function(x, ...) {
  if ("pop1" %in% names(x)) {
    i <- which.max(x$Fst)
    lines <- sprintf("Pairwise Fst ranges from %s to %s; the most differentiated pair is %s and %s.", pnum(min(x$Fst)), pnum(max(x$Fst)), x$pop1[i], x$pop2[i])
  } else {
    a <- x[x$locus == "all", ]
    lines <- c(
      sprintf("Over all loci Fst = %s%s: %s.", pnum(a$Fst), if ("Fst_low" %in% names(a)) sprintf(" (95%% CI %s to %s)", pnum(a$Fst_low), pnum(a$Fst_high)) else "",
        if (a$Fst < 0.05) "little differentiation" else if (a$Fst < 0.15) "moderate differentiation" else "great differentiation"),
      sprintf("Fis = %s: %s.", pnum(a$Fis), if (a$Fis > 0.05) "a deficit of heterozygotes within populations" else "close to random mating within populations")
    )
  }
  pop_interp(list(`Population structure` = lines),
    "Fst depends on the markers' diversity: compare it only between studies with similar markers, or also report Jost's D.",
    c("Results: Fst with its bootstrap interval, and the pairwise matrix.", pop_methods("Weir and Cockerham's (1984) estimators and the bootstrap over loci"))
  )
}
# nolint end
