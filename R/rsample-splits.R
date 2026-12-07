# Resampling schemes for population time series and populations.

make_fold_rset <- function(.data, assess_list, analysis_list, ids, attrib, subclass) {
  splits <- Map(function(a, b) {
    rsample::make_splits(list(analysis = a, assessment = b), data = .data)
  }, analysis_list, assess_list)
  rsample::new_rset(splits = splits, ids = tibble::tibble(id = ids), attrib = attrib,
                    subclass = c(subclass, "rset"))
}

#' Blocked cross-validation for population time series
#'
#' `pop_time_block_cv()` splits a time series into `v` contiguous blocks of
#' time. Each block is held out in turn, and observations within `gap`
#' time units of the block are dropped from the analysis set
#' (hv-block cross-validation; Racine, 2000), so serial correlation does
#' not leak information between training and testing. Rows sharing a time
#' value (for example several populations surveyed in the same year) stay
#' together.
#'
#' @param .data A data frame.
#' @param time <[`tidy-select`][dplyr::dplyr_tidy_select]> The time column.
#' @param v Number of blocks.
#' @param gap Number of time units dropped either side of the assessment
#'   block.
#'
#' @return An `rset` of class `pop_time_block_cv` with columns `splits`
#'   and `id`.
#' @references Racine, J. (2000). Consistent cross-validatory
#'   model-selection for dependent data: hv-block cross-validation.
#'   *Journal of Econometrics*, 99, 39-61.
#'   \doi{10.1016/S0304-4076(00)00030-0}
#' @family tidypopr resampling
#' @export
#' @examples
#' folds <- pop_time_block_cv(lynx_hudson, year, v = 5, gap = 2)
#' folds
#' range(rsample::assessment(folds$splits[[1]])$year)
pop_time_block_cv <- function(.data, time, v = 5, gap = 0) {
  check_data_frame(.data)
  col <- select_one(.data, {{ time }}, arg = "time")
  tt <- check_numeric_col(.data, col, "time")
  check_whole_number(v, min = 2)
  check_positive_number(gap, allow_zero = TRUE)
  ut <- sort(unique(tt))
  if (length(ut) < v) cli::cli_abort("{.arg v} cannot exceed the number of distinct times.")
  block <- cut(seq_along(ut), v, labels = FALSE)
  assess <- lapply(seq_len(v), function(b) which(tt %in% ut[block == b]))
  analysis <- lapply(seq_len(v), function(b) {
    rng <- range(ut[block == b])
    which(tt < rng[1] - gap | tt > rng[2] + gap)
  })
  make_fold_rset(.data, assess, analysis, sprintf("Block%02d", seq_len(v)),
                 list(v = v, gap = gap, time = col), "pop_time_block_cv")
}

#' Leave-one-population-out cross-validation
#'
#' `pop_leave_pop_out()` holds out each population (or site, colony or
#' stock) in turn, which tests how well a model transfers to a population
#' it has not seen. This is the honest way to validate models built from
#' several populations, because individuals within a population share
#' genes and environments.
#'
#' @param .data A data frame.
#' @param pop <[`tidy-select`][dplyr::dplyr_tidy_select]> The population
#'   column.
#'
#' @return An `rset` of class `pop_leave_pop_out` with columns `splits`
#'   and `id` (the held-out population).
#' @references Roberts, D. R. et al. (2017). Cross-validation strategies for
#'   data with temporal, spatial, hierarchical, or phylogenetic structure.
#'   *Ecography*, 40, 913-929. \doi{10.1111/ecog.02881}
#' @family tidypopr resampling
#' @export
#' @examples
#' folds <- pop_leave_pop_out(nancy_cats, colony)
#' folds
pop_leave_pop_out <- function(.data, pop) {
  check_data_frame(.data)
  col <- select_one(.data, {{ pop }}, arg = "pop")
  p <- as.character(.data[[col]])
  lv <- sort(unique(p))
  if (length(lv) < 2L) cli::cli_abort("At least two populations are needed.")
  assess <- lapply(lv, function(l) which(p == l))
  analysis <- lapply(lv, function(l) which(p != l))
  make_fold_rset(.data, assess, analysis, lv, list(pop = col), "pop_leave_pop_out")
}
