# Package index

## Population growth

Growth curves fitted to counts, density dependence and state-space
models.

- [`pop_growth()`](https://tidypopr.in4metrix.dev/reference/pop_growth.md)
  : Fit population growth models to counts

### Growth models

- [`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md)
  : Fit unstructured population growth models
- [`pop_growth_sim()`](https://tidypopr.in4metrix.dev/reference/pop_growth_sim.md)
  : Simulate unstructured population growth
- [`pop_density_test()`](https://tidypopr.in4metrix.dev/reference/pop_density_test.md)
  : Test for density dependence
- [`pop_gompertz_ss()`](https://tidypopr.in4metrix.dev/reference/pop_gompertz_ss.md)
  : Gompertz state-space model with process and observation error

## Matrix population models

- [`pop_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_matrix.md)
  : Analyse a matrix population model
- [`pop_sensitivity()`](https://tidypopr.in4metrix.dev/reference/pop_sensitivity.md)
  : Sensitivities and elasticities of a matrix model
- [`pop_project()`](https://tidypopr.in4metrix.dev/reference/pop_project.md)
  : Project a matrix population model

### Matrix and IPM

Matrix model tibbles, Leslie matrices, life history, LTRE, stochastic
growth and integral projection models.

- [`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md)
  [`new_pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md)
  [`is_pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md)
  : Matrix population model tibbles
- [`pop_leslie()`](https://tidypopr.in4metrix.dev/reference/pop_leslie.md)
  : Build an age-structured Leslie matrix
- [`pop_life_history()`](https://tidypopr.in4metrix.dev/reference/pop_life_history.md)
  : Life history traits from matrix population models
- [`pop_ltre()`](https://tidypopr.in4metrix.dev/reference/pop_ltre.md) :
  Life table response experiment
- [`pop_stoch_lambda()`](https://tidypopr.in4metrix.dev/reference/pop_stoch_lambda.md)
  : Stochastic population growth rate
- [`pop_ipm()`](https://tidypopr.in4metrix.dev/reference/pop_ipm.md) :
  Integral projection model from individual data

## Population viability

- [`pop_pva()`](https://tidypopr.in4metrix.dev/reference/pop_pva.md) :
  Count-based population viability analysis
- [`pop_pva_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_pva_matrix.md)
  : Matrix-based population viability analysis
- [`pop_critical_rate()`](https://tidypopr.in4metrix.dev/reference/pop_critical_rate.md)
  : Critical rate of environmental change

## Mark-recapture

- [`pop_lincoln()`](https://tidypopr.in4metrix.dev/reference/pop_lincoln.md)
  : Abundance from a two-sample mark-recapture study
- [`pop_cjs()`](https://tidypopr.in4metrix.dev/reference/pop_cjs.md) :
  Survival from capture histories: Cormack-Jolly-Seber models

### Capture-recapture

Capture history tibbles, closed and open population models.

- [`pop_capture()`](https://tidypopr.in4metrix.dev/reference/pop_capture.md)
  [`new_pop_capture()`](https://tidypopr.in4metrix.dev/reference/pop_capture.md)
  [`is_pop_capture()`](https://tidypopr.in4metrix.dev/reference/pop_capture.md)
  : Capture history tibbles
- [`pop_schnabel()`](https://tidypopr.in4metrix.dev/reference/pop_schnabel.md)
  : Multiple-census (Schnabel) abundance estimates
- [`pop_closed()`](https://tidypopr.in4metrix.dev/reference/pop_closed.md)
  : Closed population capture-recapture models
- [`pop_jolly_seber()`](https://tidypopr.in4metrix.dev/reference/pop_jolly_seber.md)
  : Jolly-Seber abundance, survival and recruitment
- [`pop_robust_design()`](https://tidypopr.in4metrix.dev/reference/pop_robust_design.md)
  : Pollock's robust design

## Distance sampling

- [`pop_distance()`](https://tidypopr.in4metrix.dev/reference/pop_distance.md)
  : Distance sampling density estimation

## Metapopulations

- [`pop_levins()`](https://tidypopr.in4metrix.dev/reference/pop_levins.md)
  : Levins metapopulation model from occupancy time series
- [`pop_ifm()`](https://tidypopr.in4metrix.dev/reference/pop_ifm.md) :
  Incidence function model
- [`pop_ifm_sim()`](https://tidypopr.in4metrix.dev/reference/pop_ifm_sim.md)
  : Simulate incidence function model dynamics
- [`pop_metapop_capacity()`](https://tidypopr.in4metrix.dev/reference/pop_metapop_capacity.md)
  : Metapopulation capacity of a fragmented landscape

## Harvest

- [`pop_msy()`](https://tidypopr.in4metrix.dev/reference/pop_msy.md) :
  Maximum sustainable yield
- [`pop_surplus_production()`](https://tidypopr.in4metrix.dev/reference/pop_surplus_production.md)
  : Surplus production (biomass dynamics) models
- [`pop_stock_recruit()`](https://tidypopr.in4metrix.dev/reference/pop_stock_recruit.md)
  : Stock-recruitment model
- [`pop_stock_recruit_fit()`](https://tidypopr.in4metrix.dev/reference/pop_stock_recruit_fit.md)
  [`predict(`*`<pop_stock_recruit_fit>`*`)`](https://tidypopr.in4metrix.dev/reference/pop_stock_recruit_fit.md)
  : Fit function for stock-recruitment engines
- [`pop_harvest_sim()`](https://tidypopr.in4metrix.dev/reference/pop_harvest_sim.md)
  : Simulate harvest strategies

## Population genetics

- [`pop_hwe()`](https://tidypopr.in4metrix.dev/reference/pop_hwe.md) :
  Hardy-Weinberg equilibrium and heterozygosity
- [`pop_fst()`](https://tidypopr.in4metrix.dev/reference/pop_fst.md) :
  F-statistics (Weir and Cockerham 1984)

### Genotypes, diversity and differentiation

- [`pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md)
  [`new_pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md)
  [`is_pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md)
  : Diploid genotype tibbles
- [`pop_allele_freq()`](https://tidypopr.in4metrix.dev/reference/pop_allele_freq.md)
  : Allele frequencies
- [`pop_diversity()`](https://tidypopr.in4metrix.dev/reference/pop_diversity.md)
  : Genetic diversity within populations
- [`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md)
  : F-statistics and genetic differentiation
- [`pop_pairwise()`](https://tidypopr.in4metrix.dev/reference/pop_pairwise.md)
  : Pairwise differentiation between populations
- [`pop_ibd()`](https://tidypopr.in4metrix.dev/reference/pop_ibd.md) :
  Isolation by distance
- [`pop_inbreeding()`](https://tidypopr.in4metrix.dev/reference/pop_inbreeding.md)
  : Pedigree inbreeding coefficients
- [`pop_bottleneck()`](https://tidypopr.in4metrix.dev/reference/pop_bottleneck.md)
  : Heterozygosity-excess bottleneck tests

## Effective population size and drift

- [`pop_ne_ld()`](https://tidypopr.in4metrix.dev/reference/pop_ne_ld.md)
  : Linkage disequilibrium estimates of effective population size
- [`pop_ne_temporal()`](https://tidypopr.in4metrix.dev/reference/pop_ne_temporal.md)
  : Temporal estimates of effective population size
- [`pop_ne_sex_ratio()`](https://tidypopr.in4metrix.dev/reference/pop_ne_sex_ratio.md)
  [`pop_ne_harmonic()`](https://tidypopr.in4metrix.dev/reference/pop_ne_sex_ratio.md)
  [`pop_ne_variance()`](https://tidypopr.in4metrix.dev/reference/pop_ne_sex_ratio.md)
  : Demographic effective population size
- [`pop_wright_fisher()`](https://tidypopr.in4metrix.dev/reference/pop_wright_fisher.md)
  : Wright-Fisher simulation of drift, selection, mutation and migration
- [`pop_fixation_prob()`](https://tidypopr.in4metrix.dev/reference/pop_fixation_prob.md)
  : Fixation probability of a new or existing allele

## Eco-evolutionary dynamics

- [`pop_eco_evo_sim()`](https://tidypopr.in4metrix.dev/reference/pop_eco_evo_sim.md)
  : Eco-evolutionary simulation with a moving optimum

## Results, tidiers and plots

- [`new_pop_result()`](https://tidypopr.in4metrix.dev/reference/new_pop_result.md)
  [`is_pop_result()`](https://tidypopr.in4metrix.dev/reference/new_pop_result.md)
  : Analysis result tibbles
- [`tidy(`*`<pop_result>`*`)`](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
  [`glance(`*`<pop_result>`*`)`](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
  [`augment(`*`<pop_result>`*`)`](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
  [`tidy(`*`<pop_stock_recruit_fit>`*`)`](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
  [`glance(`*`<pop_stock_recruit_fit>`*`)`](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
  : Tidy, glance and augment tidypopr results
- [`autoplot(`*`<pop_mpm>`*`)`](https://tidypopr.in4metrix.dev/reference/autoplot.pop_result.md)
  [`autoplot(`*`<pop_result>`*`)`](https://tidypopr.in4metrix.dev/reference/autoplot.pop_result.md)
  : Plot tidypopr results

## Tidymodels

Recipe steps, resampling schemes, metrics and parsnip engines for
population data.

- [`step_pop_growth_rate()`](https://tidypopr.in4metrix.dev/reference/step_pop_growth_rate.md)
  [`tidy(`*`<step_pop_growth_rate>`*`)`](https://tidypopr.in4metrix.dev/reference/step_pop_growth_rate.md)
  : Population growth rate features
- [`step_pop_density_lags()`](https://tidypopr.in4metrix.dev/reference/step_pop_density_lags.md)
  [`tidy(`*`<step_pop_density_lags>`*`)`](https://tidypopr.in4metrix.dev/reference/step_pop_density_lags.md)
  : Lagged log density features
- [`step_pop_connectivity()`](https://tidypopr.in4metrix.dev/reference/step_pop_connectivity.md)
  [`tidy(`*`<step_pop_connectivity>`*`)`](https://tidypopr.in4metrix.dev/reference/step_pop_connectivity.md)
  : Patch connectivity features
- [`pop_time_block_cv()`](https://tidypopr.in4metrix.dev/reference/pop_time_block_cv.md)
  : Blocked cross-validation for population time series
- [`pop_leave_pop_out()`](https://tidypopr.in4metrix.dev/reference/pop_leave_pop_out.md)
  : Leave-one-population-out cross-validation
- [`median_sym_accuracy()`](https://tidypopr.in4metrix.dev/reference/median_sym_accuracy.md)
  [`median_sym_accuracy_vec()`](https://tidypopr.in4metrix.dev/reference/median_sym_accuracy.md)
  : Median symmetric accuracy
- [`sym_signed_bias()`](https://tidypopr.in4metrix.dev/reference/sym_signed_bias.md)
  [`sym_signed_bias_vec()`](https://tidypopr.in4metrix.dev/reference/sym_signed_bias.md)
  : Symmetric signed percentage bias

## Statistical advice (tidyvisor)

- [`pop_advise()`](https://tidypopr.in4metrix.dev/reference/pop_advise.md)
  [`pop_interpret()`](https://tidypopr.in4metrix.dev/reference/pop_advise.md)
  : Statistical advice and interpretation for population analyses

## Data

- [`teasel`](https://tidypopr.in4metrix.dev/reference/teasel.md) :
  Teasel projection matrix
- [`grizzly`](https://tidypopr.in4metrix.dev/reference/grizzly.md) :
  Yellowstone grizzly bears, 1959-1997
- [`dipper`](https://tidypopr.in4metrix.dev/reference/dipper.md) :
  European dipper capture histories
- [`cultures`](https://tidypopr.in4metrix.dev/reference/cultures.md) :
  Simulated laboratory cultures
- [`reef_fish`](https://tidypopr.in4metrix.dev/reference/reef_fish.md) :
  Simulated reef fish genotypes

### Further datasets

Published data and simulated data with known true values.

- [`lynx_hudson`](https://tidypopr.in4metrix.dev/reference/lynx_hudson.md)
  : Hudson's Bay Company lynx trappings
- [`mpm_classics`](https://tidypopr.in4metrix.dev/reference/mpm_classics.md)
  : Classic matrix population models
- [`mpm_hudsonia`](https://tidypopr.in4metrix.dev/reference/mpm_hudsonia.md)
  : Mountain golden heather matrices
- [`snowshoe_hares`](https://tidypopr.in4metrix.dev/reference/snowshoe_hares.md)
  : Snowshoe hare capture histories
- [`nancy_cats`](https://tidypopr.in4metrix.dev/reference/nancy_cats.md)
  : Microsatellite genotypes of urban cats in Nancy
- [`nancy_coords`](https://tidypopr.in4metrix.dev/reference/nancy_coords.md)
  : Locations of the Nancy cat colonies
- [`ipm_plants`](https://tidypopr.in4metrix.dev/reference/ipm_plants.md)
  : Simulated plant size and fate data for an IPM (simulated)
- [`line_transects`](https://tidypopr.in4metrix.dev/reference/line_transects.md)
  : Simulated line transect distances (simulated)
- [`metapop_sim`](https://tidypopr.in4metrix.dev/reference/metapop_sim.md)
  : Simulated metapopulation occupancy (simulated)
- [`fishery_sim`](https://tidypopr.in4metrix.dev/reference/fishery_sim.md)
  : Simulated fishery catch and CPUE (simulated)
- [`salmon_sim`](https://tidypopr.in4metrix.dev/reference/salmon_sim.md)
  : Simulated salmon stock and recruitment (simulated)
- [`ne_sim`](https://tidypopr.in4metrix.dev/reference/ne_sim.md) :
  Simulated temporal genetic samples (simulated)
- [`pedigree_sim`](https://tidypopr.in4metrix.dev/reference/pedigree_sim.md)
  : Example pedigree with known inbreeding (simulated)
- [`robust_sim`](https://tidypopr.in4metrix.dev/reference/robust_sim.md)
  : Simulated robust design capture histories (simulated)

## Methods from other packages

- [`reexports`](https://tidypopr.in4metrix.dev/reference/reexports.md)
  [`tidy`](https://tidypopr.in4metrix.dev/reference/reexports.md)
  [`glance`](https://tidypopr.in4metrix.dev/reference/reexports.md)
  [`augment`](https://tidypopr.in4metrix.dev/reference/reexports.md)
  [`required_pkgs`](https://tidypopr.in4metrix.dev/reference/reexports.md)
  [`autoplot`](https://tidypopr.in4metrix.dev/reference/reexports.md) :
  Objects exported from other packages
