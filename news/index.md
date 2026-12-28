# Changelog

## tidypopr 0.1.0

First release. The base build and the extended population models are
merged into one package.

- tidypopr now needs recipes 1.0.9 or later, not 1.1.0, so it installs
  on the R that Ubuntu 24.04 and Debian ship. It uses no recipes feature
  newer than 1.0.9.

- Installation instructions now recommend r-universe binaries (no Rtools
  or Xcode needed on Windows or macOS), and there is a new Installation
  and troubleshooting article.

### Base build

- Population growth models
  ([`pop_growth()`](https://tidypopr.in4metrix.dev/reference/pop_growth.md)):
  exponential, logistic and Gompertz curves by maximum likelihood,
  compared by AIC.
- Matrix population models
  ([`pop_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_matrix.md),
  [`pop_sensitivity()`](https://tidypopr.in4metrix.dev/reference/pop_sensitivity.md),
  [`pop_project()`](https://tidypopr.in4metrix.dev/reference/pop_project.md)):
  growth rate, stable stages, reproductive values, sensitivities,
  elasticities, R0, generation time, and deterministic and stochastic
  projection.
- Count-based population viability analysis
  ([`pop_pva()`](https://tidypopr.in4metrix.dev/reference/pop_pva.md))
  with the diffusion approximation and bootstrap limits.
- Mark-recapture: Chapman’s estimator
  ([`pop_lincoln()`](https://tidypopr.in4metrix.dev/reference/pop_lincoln.md))
  and Cormack-Jolly-Seber survival models
  ([`pop_cjs()`](https://tidypopr.in4metrix.dev/reference/pop_cjs.md)).
- Hardy-Weinberg tests and heterozygosity
  ([`pop_hwe()`](https://tidypopr.in4metrix.dev/reference/pop_hwe.md))
  and Weir and Cockerham’s F-statistics
  ([`pop_fst()`](https://tidypopr.in4metrix.dev/reference/pop_fst.md)).
- Each method is checked in the tests against an established package:
  popbio, marked, FSA, HardyWeinberg and hierfstat.
- [`pop_advise()`](https://tidypopr.in4metrix.dev/reference/pop_advise.md)
  and
  [`pop_interpret()`](https://tidypopr.in4metrix.dev/reference/pop_advise.md)
  give statistical advice and plain-language results, also through the
  tidyvisor package.
- Data: `teasel`, `grizzly`, `dipper`, `cultures` and `reef_fish`.

### Extended population models

- Growth models:
  [`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md)
  (theta-logistic, Ricker, Beverton-Holt and others),
  [`pop_growth_sim()`](https://tidypopr.in4metrix.dev/reference/pop_growth_sim.md),
  parametric bootstrap tests for density dependence
  ([`pop_density_test()`](https://tidypopr.in4metrix.dev/reference/pop_density_test.md))
  and a Gompertz state-space model
  ([`pop_gompertz_ss()`](https://tidypopr.in4metrix.dev/reference/pop_gompertz_ss.md)).
- Matrix and IPM: matrix model tibbles
  ([`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md)),
  Leslie matrices
  ([`pop_leslie()`](https://tidypopr.in4metrix.dev/reference/pop_leslie.md)),
  life history traits
  ([`pop_life_history()`](https://tidypopr.in4metrix.dev/reference/pop_life_history.md)),
  life table response experiments
  ([`pop_ltre()`](https://tidypopr.in4metrix.dev/reference/pop_ltre.md)),
  stochastic growth rate
  ([`pop_stoch_lambda()`](https://tidypopr.in4metrix.dev/reference/pop_stoch_lambda.md))
  and integral projection models
  ([`pop_ipm()`](https://tidypopr.in4metrix.dev/reference/pop_ipm.md)).
- Viability: matrix-based viability analysis
  ([`pop_pva_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_pva_matrix.md))
  and the critical rate of environmental change
  ([`pop_critical_rate()`](https://tidypopr.in4metrix.dev/reference/pop_critical_rate.md)).
- Capture-recapture: capture history tibbles
  ([`pop_capture()`](https://tidypopr.in4metrix.dev/reference/pop_capture.md)),
  Schnabel estimates
  ([`pop_schnabel()`](https://tidypopr.in4metrix.dev/reference/pop_schnabel.md)),
  closed population models
  ([`pop_closed()`](https://tidypopr.in4metrix.dev/reference/pop_closed.md)),
  Jolly-Seber
  ([`pop_jolly_seber()`](https://tidypopr.in4metrix.dev/reference/pop_jolly_seber.md))
  and Pollock’s robust design
  ([`pop_robust_design()`](https://tidypopr.in4metrix.dev/reference/pop_robust_design.md)).
- Distance sampling
  ([`pop_distance()`](https://tidypopr.in4metrix.dev/reference/pop_distance.md)).
- Metapopulations: Levins model
  ([`pop_levins()`](https://tidypopr.in4metrix.dev/reference/pop_levins.md)),
  incidence function model
  ([`pop_ifm()`](https://tidypopr.in4metrix.dev/reference/pop_ifm.md),
  [`pop_ifm_sim()`](https://tidypopr.in4metrix.dev/reference/pop_ifm_sim.md))
  and metapopulation capacity
  ([`pop_metapop_capacity()`](https://tidypopr.in4metrix.dev/reference/pop_metapop_capacity.md)).
- Harvest: maximum sustainable yield
  ([`pop_msy()`](https://tidypopr.in4metrix.dev/reference/pop_msy.md)),
  surplus production
  ([`pop_surplus_production()`](https://tidypopr.in4metrix.dev/reference/pop_surplus_production.md)),
  stock-recruitment
  ([`pop_stock_recruit()`](https://tidypopr.in4metrix.dev/reference/pop_stock_recruit.md))
  and harvest strategy simulation
  ([`pop_harvest_sim()`](https://tidypopr.in4metrix.dev/reference/pop_harvest_sim.md)).
- Population genetics: genotype tibbles
  ([`pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md)),
  allele frequencies, diversity, F-statistics and Jost’s D
  ([`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md)),
  pairwise differentiation, isolation by distance, pedigree inbreeding
  and bottleneck tests.
- Effective population size and drift: linkage disequilibrium, temporal
  and demographic Ne, Wright-Fisher simulation and fixation
  probabilities.
- Eco-evolutionary simulation with a moving optimum
  ([`pop_eco_evo_sim()`](https://tidypopr.in4metrix.dev/reference/pop_eco_evo_sim.md)).
- Tidymodels: recipe steps
  ([`step_pop_growth_rate()`](https://tidypopr.in4metrix.dev/reference/step_pop_growth_rate.md),
  [`step_pop_density_lags()`](https://tidypopr.in4metrix.dev/reference/step_pop_density_lags.md),
  [`step_pop_connectivity()`](https://tidypopr.in4metrix.dev/reference/step_pop_connectivity.md)),
  blocked and leave-one-population-out resampling, accuracy metrics and
  a parsnip stock-recruitment model.
- Data: `lynx_hudson`, `mpm_classics`, `mpm_hudsonia`, `snowshoe_hares`,
  `nancy_cats`, `nancy_coords` and the simulated `ipm_plants`,
  `line_transects`, `metapop_sim`, `fishery_sim`, `salmon_sim`,
  `ne_sim`, `pedigree_sim` and `robust_sim`.
- Where names overlapped, the base build’s functions and datasets were
  kept; the extended matrix-based viability analysis is
  [`pop_pva_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_pva_matrix.md)
  and the extended F-statistics are
  [`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md).
- The loggerhead sea turtle matrix in `mpm_classics` is the five-stage
  model of Crowder et al. (1994), lambda 0.952; its documentation now
  explains how it differs from the seven-stage model of Crouse et al.
  (1987).
