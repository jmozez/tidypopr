# tidypopr 0.1.0

First release. The base build and the extended population models are
merged into one package.

* tidypopr now needs recipes 1.0.9 or later, not 1.1.0, so it installs on
  the R that Ubuntu 24.04 and Debian ship. It uses no recipes feature newer
  than 1.0.9.

* Installation instructions now recommend r-universe binaries (no Rtools or Xcode
  needed on Windows or macOS), and there is a new Installation and
  troubleshooting article.

## Base build

* Population growth models (`pop_growth()`): exponential, logistic and
  Gompertz curves by maximum likelihood, compared by AIC.
* Matrix population models (`pop_matrix()`, `pop_sensitivity()`,
  `pop_project()`): growth rate, stable stages, reproductive values,
  sensitivities, elasticities, R0, generation time, and deterministic and
  stochastic projection.
* Count-based population viability analysis (`pop_pva()`) with the
  diffusion approximation and bootstrap limits.
* Mark-recapture: Chapman's estimator (`pop_lincoln()`) and
  Cormack-Jolly-Seber survival models (`pop_cjs()`).
* Hardy-Weinberg tests and heterozygosity (`pop_hwe()`) and Weir and
  Cockerham's F-statistics (`pop_fst()`).
* Each method is checked in the tests against an established package:
  popbio, marked, FSA, HardyWeinberg and hierfstat.
* `pop_advise()` and `pop_interpret()` give statistical advice and
  plain-language results, also through the tidyvisor package.
* Data: `teasel`, `grizzly`, `dipper`, `cultures` and `reef_fish`.

## Extended population models

* Growth models: `pop_growth_fit()` (theta-logistic, Ricker,
  Beverton-Holt and others), `pop_growth_sim()`, parametric bootstrap
  tests for density dependence (`pop_density_test()`) and a Gompertz
  state-space model (`pop_gompertz_ss()`).
* Matrix and IPM: matrix model tibbles (`pop_mpm()`), Leslie matrices
  (`pop_leslie()`), life history traits (`pop_life_history()`), life table
  response experiments (`pop_ltre()`), stochastic growth rate
  (`pop_stoch_lambda()`) and integral projection models (`pop_ipm()`).
* Viability: matrix-based viability analysis (`pop_pva_matrix()`) and the
  critical rate of environmental change (`pop_critical_rate()`).
* Capture-recapture: capture history tibbles (`pop_capture()`), Schnabel
  estimates (`pop_schnabel()`), closed population models
  (`pop_closed()`), Jolly-Seber (`pop_jolly_seber()`) and Pollock's robust
  design (`pop_robust_design()`).
* Distance sampling (`pop_distance()`).
* Metapopulations: Levins model (`pop_levins()`), incidence function model
  (`pop_ifm()`, `pop_ifm_sim()`) and metapopulation capacity
  (`pop_metapop_capacity()`).
* Harvest: maximum sustainable yield (`pop_msy()`), surplus production
  (`pop_surplus_production()`), stock-recruitment (`pop_stock_recruit()`)
  and harvest strategy simulation (`pop_harvest_sim()`).
* Population genetics: genotype tibbles (`pop_genotypes()`), allele
  frequencies, diversity, F-statistics and Jost's D
  (`pop_differentiation()`), pairwise differentiation, isolation by
  distance, pedigree inbreeding and bottleneck tests.
* Effective population size and drift: linkage disequilibrium, temporal
  and demographic Ne, Wright-Fisher simulation and fixation probabilities.
* Eco-evolutionary simulation with a moving optimum (`pop_eco_evo_sim()`).
* Tidymodels: recipe steps (`step_pop_growth_rate()`,
  `step_pop_density_lags()`, `step_pop_connectivity()`), blocked and
  leave-one-population-out resampling, accuracy metrics and a parsnip
  stock-recruitment model.
* Data: `lynx_hudson`, `mpm_classics`, `mpm_hudsonia`, `snowshoe_hares`,
  `nancy_cats`, `nancy_coords` and the simulated `ipm_plants`,
  `line_transects`, `metapop_sim`, `fishery_sim`, `salmon_sim`, `ne_sim`,
  `pedigree_sim` and `robust_sim`.
* Where names overlapped, the base build's functions and datasets were
  kept; the extended matrix-based viability analysis is `pop_pva_matrix()`
  and the extended F-statistics are `pop_differentiation()`.
* The loggerhead sea turtle matrix in `mpm_classics` is the five-stage
  model of Crowder et al. (1994), lambda 0.952; its documentation now
  explains how it differs from the seven-stage model of Crouse et al.
  (1987).
