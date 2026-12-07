#' tidypopr: Tidy Population Dynamics for Ecology and Genetics
#'
#' tidypopr brings ecological and genetic population dynamics into the
#' tidyverse and tidymodels. Every user-facing function takes a data frame
#' first, uses tidy evaluation for column arguments and returns a tibble
#' or a tibble subclass, so analyses read as pipelines.
#'
#' The package is organised into modules:
#'
#' * **Growth**: [pop_growth()] (exponential, logistic and Gompertz curves by
#'   maximum likelihood), [pop_growth_fit()] (adds theta-logistic, Ricker and
#'   Beverton-Holt), [pop_growth_sim()], [pop_density_test()] and
#'   [pop_gompertz_ss()].
#' * **Matrix and integral projection models**: [pop_matrix()],
#'   [pop_sensitivity()] and [pop_project()] for a single matrix;
#'   [pop_mpm()], [pop_leslie()], [pop_life_history()], [pop_ltre()],
#'   [pop_stoch_lambda()] and [pop_ipm()] for collections of matrices.
#' * **Viability**: [pop_pva()] (counts) and [pop_pva_matrix()].
#' * **Capture-recapture**: [pop_lincoln()], [pop_cjs()], [pop_capture()],
#'   [pop_schnabel()], [pop_closed()], [pop_jolly_seber()] and
#'   [pop_robust_design()].
#' * **Distance sampling**: [pop_distance()].
#' * **Metapopulations**: [pop_levins()], [pop_ifm()], [pop_ifm_sim()] and
#'   [pop_metapop_capacity()].
#' * **Harvesting**: [pop_msy()], [pop_surplus_production()] and
#'   [pop_harvest_sim()].
#' * **Population genetics**: [pop_hwe()], [pop_fst()],
#'   [pop_genotypes()], [pop_allele_freq()], [pop_diversity()],
#'   [pop_differentiation()], [pop_pairwise()], [pop_inbreeding()],
#'   [pop_ibd()] and [pop_bottleneck()].
#' * **Effective population size**: [pop_ne_temporal()], [pop_ne_ld()],
#'   [pop_ne_sex_ratio()], [pop_ne_harmonic()] and [pop_ne_variance()].
#' * **Drift, selection and eco-evolutionary dynamics**:
#'   [pop_wright_fisher()], [pop_fixation_prob()], [pop_critical_rate()]
#'   and [pop_eco_evo_sim()].
#' * **tidymodels**: [step_pop_growth_rate()], [step_pop_density_lags()],
#'   [step_pop_connectivity()], [pop_time_block_cv()],
#'   [pop_leave_pop_out()], [median_sym_accuracy()], [sym_signed_bias()]
#'   and [pop_stock_recruit()].
#' * **Advice**: [pop_advise()] and [pop_interpret()] give statistical
#'   advice, with the tidyvisor package.
#' * **Reporting**: `tidy()`, `glance()`, `augment()` and `autoplot()`
#'   methods.
#'
#' All numerical methods are written in base R and `stats`.
#'
#' @keywords internal
"_PACKAGE"

## usethis namespace: start
#' @importFrom rlang .data .env := %||%
#' @importFrom generics tidy glance augment required_pkgs
#' @importFrom recipes prep bake
#' @importFrom ggplot2 autoplot
#' @importFrom stats predict
#' @importFrom dplyr dplyr_reconstruct
#' @importFrom pillar tbl_sum
#' @importFrom utils head
## usethis namespace: end
NULL

#' @export
generics::tidy

#' @export
generics::glance

#' @export
generics::augment

#' @export
generics::required_pkgs

#' @export
ggplot2::autoplot

utils::globalVariables(c("density", "object", "new_data"))

.onLoad <- function(libname, pkgname) {
  make_pop_stock_recruit()
  invisible()
}
