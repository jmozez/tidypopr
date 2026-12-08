# tidypopr: Tidy Population Dynamics for Ecology and Genetics

tidypopr brings ecological and genetic population dynamics into the
tidyverse and tidymodels. Every user-facing function takes a data frame
first, uses tidy evaluation for column arguments and returns a tibble or
a tibble subclass, so analyses read as pipelines.

## Details

The package is organised into modules:

- **Growth**:
  [`pop_growth()`](https://tidypopr.in4metrix.dev/reference/pop_growth.md)
  (exponential, logistic and Gompertz curves by maximum likelihood),
  [`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md)
  (adds theta-logistic, Ricker and Beverton-Holt),
  [`pop_growth_sim()`](https://tidypopr.in4metrix.dev/reference/pop_growth_sim.md),
  [`pop_density_test()`](https://tidypopr.in4metrix.dev/reference/pop_density_test.md)
  and
  [`pop_gompertz_ss()`](https://tidypopr.in4metrix.dev/reference/pop_gompertz_ss.md).

- **Matrix and integral projection models**:
  [`pop_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_matrix.md),
  [`pop_sensitivity()`](https://tidypopr.in4metrix.dev/reference/pop_sensitivity.md)
  and
  [`pop_project()`](https://tidypopr.in4metrix.dev/reference/pop_project.md)
  for a single matrix;
  [`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md),
  [`pop_leslie()`](https://tidypopr.in4metrix.dev/reference/pop_leslie.md),
  [`pop_life_history()`](https://tidypopr.in4metrix.dev/reference/pop_life_history.md),
  [`pop_ltre()`](https://tidypopr.in4metrix.dev/reference/pop_ltre.md),
  [`pop_stoch_lambda()`](https://tidypopr.in4metrix.dev/reference/pop_stoch_lambda.md)
  and [`pop_ipm()`](https://tidypopr.in4metrix.dev/reference/pop_ipm.md)
  for collections of matrices.

- **Viability**:
  [`pop_pva()`](https://tidypopr.in4metrix.dev/reference/pop_pva.md)
  (counts) and
  [`pop_pva_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_pva_matrix.md).

- **Capture-recapture**:
  [`pop_lincoln()`](https://tidypopr.in4metrix.dev/reference/pop_lincoln.md),
  [`pop_cjs()`](https://tidypopr.in4metrix.dev/reference/pop_cjs.md),
  [`pop_capture()`](https://tidypopr.in4metrix.dev/reference/pop_capture.md),
  [`pop_schnabel()`](https://tidypopr.in4metrix.dev/reference/pop_schnabel.md),
  [`pop_closed()`](https://tidypopr.in4metrix.dev/reference/pop_closed.md),
  [`pop_jolly_seber()`](https://tidypopr.in4metrix.dev/reference/pop_jolly_seber.md)
  and
  [`pop_robust_design()`](https://tidypopr.in4metrix.dev/reference/pop_robust_design.md).

- **Distance sampling**:
  [`pop_distance()`](https://tidypopr.in4metrix.dev/reference/pop_distance.md).

- **Metapopulations**:
  [`pop_levins()`](https://tidypopr.in4metrix.dev/reference/pop_levins.md),
  [`pop_ifm()`](https://tidypopr.in4metrix.dev/reference/pop_ifm.md),
  [`pop_ifm_sim()`](https://tidypopr.in4metrix.dev/reference/pop_ifm_sim.md)
  and
  [`pop_metapop_capacity()`](https://tidypopr.in4metrix.dev/reference/pop_metapop_capacity.md).

- **Harvesting**:
  [`pop_msy()`](https://tidypopr.in4metrix.dev/reference/pop_msy.md),
  [`pop_surplus_production()`](https://tidypopr.in4metrix.dev/reference/pop_surplus_production.md)
  and
  [`pop_harvest_sim()`](https://tidypopr.in4metrix.dev/reference/pop_harvest_sim.md).

- **Population genetics**:
  [`pop_hwe()`](https://tidypopr.in4metrix.dev/reference/pop_hwe.md),
  [`pop_fst()`](https://tidypopr.in4metrix.dev/reference/pop_fst.md),
  [`pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md),
  [`pop_allele_freq()`](https://tidypopr.in4metrix.dev/reference/pop_allele_freq.md),
  [`pop_diversity()`](https://tidypopr.in4metrix.dev/reference/pop_diversity.md),
  [`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md),
  [`pop_pairwise()`](https://tidypopr.in4metrix.dev/reference/pop_pairwise.md),
  [`pop_inbreeding()`](https://tidypopr.in4metrix.dev/reference/pop_inbreeding.md),
  [`pop_ibd()`](https://tidypopr.in4metrix.dev/reference/pop_ibd.md) and
  [`pop_bottleneck()`](https://tidypopr.in4metrix.dev/reference/pop_bottleneck.md).

- **Effective population size**:
  [`pop_ne_temporal()`](https://tidypopr.in4metrix.dev/reference/pop_ne_temporal.md),
  [`pop_ne_ld()`](https://tidypopr.in4metrix.dev/reference/pop_ne_ld.md),
  [`pop_ne_sex_ratio()`](https://tidypopr.in4metrix.dev/reference/pop_ne_sex_ratio.md),
  [`pop_ne_harmonic()`](https://tidypopr.in4metrix.dev/reference/pop_ne_sex_ratio.md)
  and
  [`pop_ne_variance()`](https://tidypopr.in4metrix.dev/reference/pop_ne_sex_ratio.md).

- **Drift, selection and eco-evolutionary dynamics**:
  [`pop_wright_fisher()`](https://tidypopr.in4metrix.dev/reference/pop_wright_fisher.md),
  [`pop_fixation_prob()`](https://tidypopr.in4metrix.dev/reference/pop_fixation_prob.md),
  [`pop_critical_rate()`](https://tidypopr.in4metrix.dev/reference/pop_critical_rate.md)
  and
  [`pop_eco_evo_sim()`](https://tidypopr.in4metrix.dev/reference/pop_eco_evo_sim.md).

- **tidymodels**:
  [`step_pop_growth_rate()`](https://tidypopr.in4metrix.dev/reference/step_pop_growth_rate.md),
  [`step_pop_density_lags()`](https://tidypopr.in4metrix.dev/reference/step_pop_density_lags.md),
  [`step_pop_connectivity()`](https://tidypopr.in4metrix.dev/reference/step_pop_connectivity.md),
  [`pop_time_block_cv()`](https://tidypopr.in4metrix.dev/reference/pop_time_block_cv.md),
  [`pop_leave_pop_out()`](https://tidypopr.in4metrix.dev/reference/pop_leave_pop_out.md),
  [`median_sym_accuracy()`](https://tidypopr.in4metrix.dev/reference/median_sym_accuracy.md),
  [`sym_signed_bias()`](https://tidypopr.in4metrix.dev/reference/sym_signed_bias.md)
  and
  [`pop_stock_recruit()`](https://tidypopr.in4metrix.dev/reference/pop_stock_recruit.md).

- **Advice**:
  [`pop_advise()`](https://tidypopr.in4metrix.dev/reference/pop_advise.md)
  and
  [`pop_interpret()`](https://tidypopr.in4metrix.dev/reference/pop_advise.md)
  give statistical advice, with the tidyvisor package.

- **Reporting**:
  [`tidy()`](https://generics.r-lib.org/reference/tidy.html),
  [`glance()`](https://generics.r-lib.org/reference/glance.html),
  [`augment()`](https://generics.r-lib.org/reference/augment.html) and
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  methods.

All numerical methods are written in base R and `stats`.

## See also

Useful links:

- <https://tidypopr.in4metrix.dev/>

- <https://github.com/jmozez/tidypopr>

- Report bugs at <https://github.com/jmozez/tidypopr/issues>

## Author

**Maintainer**: Jimmy Moses <jimmy.moses@pnguot.ac.pg>
([ORCID](https://orcid.org/0000-0003-3342-2384)) \[copyright holder\]

Authors:

- Jimmy Moses <jimmy.moses@pnguot.ac.pg>
  ([ORCID](https://orcid.org/0000-0003-3342-2384)) \[copyright holder\]
