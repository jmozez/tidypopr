# recipes steps for population time series and patch networks.

#' Population growth rate features
#'
#' `step_pop_growth_rate()` creates a *specification* of a recipe step that
#' adds the realised per-capita growth rate of abundance columns,
#' \eqn{\log(N_t + c) - \log(N_{t-k} + c)}, where \eqn{k} is `lag` and
#' \eqn{c} is `offset`. The data must hold a single time series in time
#' order; the first `lag` rows get `NA`.
#'
#' @param recipe A recipe object.
#' @param ... Selector functions choosing the abundance columns.
#' @param role Role for the new columns.
#' @param trained A logical to indicate if the step has been trained.
#' @param lag Number of time steps.
#' @param offset Constant added before taking logs (for zero counts).
#' @param columns The selected columns. Filled in by [recipes::prep()].
#' @param skip Should the step be skipped when the recipe is baked by
#'   [recipes::bake()]?
#' @param id A character string that is unique to this step.
#'
#' @return An updated version of `recipe` with the new step added. When you
#'   [tidy()][recipes::tidy.recipe()] this step, a tibble with columns
#'   `terms`, `lag` and `id` is returned.
#' @family tidypopr recipe steps
#' @export
#' @examples
#' rec <- recipes::recipe(trappings ~ year, data = lynx_hudson) |>
#'   step_pop_growth_rate(trappings, role = "predictor") |>
#'   recipes::prep()
#' head(recipes::bake(rec, new_data = NULL))
step_pop_growth_rate <- function(recipe, ..., role = "predictor", trained = FALSE, lag = 1,
                                 offset = 0, columns = NULL, skip = FALSE,
                                 id = recipes::rand_id("pop_growth_rate")) {
  check_whole_number(lag)
  check_positive_number(offset, allow_zero = TRUE)
  recipes::add_step(recipe, step_pop_growth_rate_new(
    terms = rlang::enquos(...), role = role, trained = trained, lag = lag, offset = offset,
    columns = columns, skip = skip, id = id
  ))
}

step_pop_growth_rate_new <- function(terms, role, trained, lag, offset, columns, skip, id) {
  recipes::step(subclass = "pop_growth_rate", terms = terms, role = role, trained = trained,
                lag = lag, offset = offset, columns = columns, skip = skip, id = id)
}

#' @exportS3Method recipes::prep
prep.step_pop_growth_rate <- function(x, training, info = NULL, ...) {
  col_names <- recipes::recipes_eval_select(x$terms, training, info)
  for (col in col_names) check_numeric_col(training, col, "...")
  step_pop_growth_rate_new(terms = x$terms, role = x$role, trained = TRUE, lag = x$lag,
                           offset = x$offset, columns = col_names, skip = x$skip, id = x$id)
}

lag_vec <- function(v, k) {
  if (k >= length(v)) {
    return(rep(NA_real_, length(v)))
  }
  c(rep(NA_real_, k), v[seq_len(length(v) - k)])
}

#' @exportS3Method recipes::bake
bake.step_pop_growth_rate <- function(object, new_data, ...) {
  recipes::check_new_data(object$columns, object, new_data)
  for (col in object$columns) {
    lv <- log(new_data[[col]] + object$offset)
    new_data[[paste0(col, "_growth")]] <- lv - lag_vec(lv, object$lag)
  }
  tibble::as_tibble(new_data)
}

#' @export
print.step_pop_growth_rate <- function(x, width = max(20, options()$width - 35), ...) {
  recipes::print_step(x$columns, x$terms, x$trained, "Population growth rate of ", width)
  invisible(x)
}

#' @rdname step_pop_growth_rate
#' @param x A step object.
#' @exportS3Method generics::tidy
tidy.step_pop_growth_rate <- function(x, ...) {
  terms <- if (recipes::is_trained(x)) unname(x$columns) else recipes::sel2char(x$terms)
  tibble::tibble(terms = terms, lag = rep(x$lag, length(terms)), id = x$id)
}

#' Lagged log density features
#'
#' `step_pop_density_lags()` creates a *specification* of a recipe step
#' that adds lagged (log) abundance columns, \eqn{\log(N_{t-k} + c)} for
#' each \eqn{k} in `lags`. These are the predictors of density-dependent
#' (Ricker, Gompertz and higher order autoregressive) population models
#' (Royama, 1992). The data must hold a single time series in time order.
#'
#' @inheritParams step_pop_growth_rate
#' @param lags Positive whole numbers giving the lags.
#' @param log Take logs?
#'
#' @return An updated version of `recipe` with the new step added. When you
#'   [tidy()][recipes::tidy.recipe()] this step, a tibble with columns
#'   `terms`, `lag` and `id` is returned.
#' @references Royama, T. (1992). *Analytical Population Dynamics*.
#'   Chapman and Hall, London. \doi{10.1007/978-94-011-2916-9}
#' @family tidypopr recipe steps
#' @export
#' @examples
#' rec <- recipes::recipe(trappings ~ ., data = lynx_hudson) |>
#'   step_pop_density_lags(trappings, lags = 1:2) |>
#'   recipes::prep()
#' head(recipes::bake(rec, new_data = NULL))
step_pop_density_lags <- function(recipe, ..., role = "predictor", trained = FALSE,
                                  lags = 1, log = TRUE, offset = 0, columns = NULL,
                                  skip = FALSE, id = recipes::rand_id("pop_density_lags")) {
  if (!is.numeric(lags) || any(lags < 1) || any(lags != round(lags))) {
    cli::cli_abort("{.arg lags} must be positive whole numbers.")
  }
  recipes::add_step(recipe, step_pop_density_lags_new(
    terms = rlang::enquos(...), role = role, trained = trained, lags = lags, log = log,
    offset = offset, columns = columns, skip = skip, id = id
  ))
}

step_pop_density_lags_new <- function(terms, role, trained, lags, log, offset, columns, skip,
                                      id) {
  recipes::step(subclass = "pop_density_lags", terms = terms, role = role, trained = trained,
                lags = lags, log = log, offset = offset, columns = columns, skip = skip, id = id)
}

#' @exportS3Method recipes::prep
prep.step_pop_density_lags <- function(x, training, info = NULL, ...) {
  col_names <- recipes::recipes_eval_select(x$terms, training, info)
  for (col in col_names) check_numeric_col(training, col, "...")
  step_pop_density_lags_new(terms = x$terms, role = x$role, trained = TRUE, lags = x$lags,
                            log = x$log, offset = x$offset, columns = col_names, skip = x$skip,
                            id = x$id)
}

#' @exportS3Method recipes::bake
bake.step_pop_density_lags <- function(object, new_data, ...) {
  recipes::check_new_data(object$columns, object, new_data)
  for (col in object$columns) {
    v <- new_data[[col]] + object$offset
    if (object$log) v <- log(v)
    for (k in object$lags) {
      new_data[[paste0(col, if (object$log) "_loglag" else "_lag", k)]] <- lag_vec(v, k)
    }
  }
  tibble::as_tibble(new_data)
}

#' @export
print.step_pop_density_lags <- function(x, width = max(20, options()$width - 35), ...) {
  recipes::print_step(x$columns, x$terms, x$trained, "Lagged density features from ", width)
  invisible(x)
}

#' @rdname step_pop_density_lags
#' @param x A step object.
#' @exportS3Method generics::tidy
tidy.step_pop_density_lags <- function(x, ...) {
  terms <- if (recipes::is_trained(x)) unname(x$columns) else recipes::sel2char(x$terms)
  grid <- expand.grid(lag = x$lags, terms = terms, stringsAsFactors = FALSE)
  tibble::tibble(terms = grid$terms, lag = grid$lag, id = rep(x$id, nrow(grid)))
}

#' Patch connectivity features
#'
#' `step_pop_connectivity()` creates a *specification* of a recipe step
#' that adds Hanski's (1994) connectivity of each patch to the occupied
#' patches of the training set,
#' \eqn{S_i = \sum_j O_j \exp(-\alpha d_{ij}) A_j^b}, where the sum runs
#' over training patches other than \eqn{i} itself (patches at distance
#' zero are skipped). The occupied source patches are learnt by
#' [recipes::prep()], so new patches are scored against the training
#' landscape. Connectivity is a key predictor in occupancy and species
#' distribution models of metapopulations.
#'
#' @inheritParams step_pop_growth_rate
#' @param ... Selector functions choosing exactly two coordinate columns,
#'   x then y.
#' @param occupied Name of the occupancy column (0 or 1) in the training
#'   data.
#' @param area Optional name of a patch area column in the training data.
#' @param alpha Dispersal parameter (inverse mean dispersal distance).
#' @param b Scaling of emigration with source patch area.
#' @param sources Learnt source patches. Filled in by [recipes::prep()].
#'
#' @return An updated version of `recipe` with the new step added. When you
#'   [tidy()][recipes::tidy.recipe()] this step, a tibble with columns
#'   `terms`, `n_sources` and `id` is returned.
#' @references Hanski, I. (1994). A practical model of metapopulation
#'   dynamics. *Journal of Animal Ecology*, 63, 151-162.
#'   \doi{10.2307/5591}
#' @family tidypopr recipe steps
#' @export
#' @examples
#' snap <- dplyr::filter(metapop_sim, year == 10)
#' rec <- recipes::recipe(occupied ~ x + y + area, data = snap) |>
#'   step_pop_connectivity(x, y, occupied = "occupied", area = "area", alpha = 1) |>
#'   recipes::prep()
#' head(recipes::bake(rec, new_data = NULL))
step_pop_connectivity <- function(recipe, ..., occupied, area = NULL, alpha = 1, b = 0.5,
                                  role = "predictor", trained = FALSE, sources = NULL,
                                  columns = NULL, skip = FALSE,
                                  id = recipes::rand_id("pop_connectivity")) {
  if (!rlang::is_string(occupied)) cli::cli_abort("{.arg occupied} must be a column name.")
  if (!is.null(area) && !rlang::is_string(area)) {
    cli::cli_abort("{.arg area} must be a column name.")
  }
  check_positive_number(alpha)
  recipes::add_step(recipe, step_pop_connectivity_new(
    terms = rlang::enquos(...), occupied = occupied, area = area, alpha = alpha, b = b,
    role = role, trained = trained, sources = sources, columns = columns, skip = skip, id = id
  ))
}

step_pop_connectivity_new <- function(terms, occupied, area, alpha, b, role, trained, sources,
                                      columns, skip, id) {
  recipes::step(subclass = "pop_connectivity", terms = terms, occupied = occupied, area = area,
                alpha = alpha, b = b, role = role, trained = trained, sources = sources,
                columns = columns, skip = skip, id = id)
}

#' @exportS3Method recipes::prep
prep.step_pop_connectivity <- function(x, training, info = NULL, ...) {
  col_names <- recipes::recipes_eval_select(x$terms, training, info)
  if (length(col_names) != 2L) {
    cli::cli_abort("{.fn step_pop_connectivity} needs exactly two coordinate columns.")
  }
  if (!x$occupied %in% names(training)) {
    cli::cli_abort("Column {.field {x$occupied}} is not in the training data.")
  }
  occ <- as.numeric(training[[x$occupied]])
  keep <- occ %in% 1
  w <- if (is.null(x$area)) rep(1, nrow(training)) else training[[x$area]]^x$b
  sources <- tibble::tibble(x = training[[col_names[1]]][keep],
                            y = training[[col_names[2]]][keep], weight = w[keep])
  step_pop_connectivity_new(terms = x$terms, occupied = x$occupied, area = x$area,
                            alpha = x$alpha, b = x$b, role = x$role, trained = TRUE,
                            sources = sources, columns = col_names, skip = x$skip, id = x$id)
}

#' @exportS3Method recipes::bake
bake.step_pop_connectivity <- function(object, new_data, ...) {
  recipes::check_new_data(object$columns, object, new_data)
  src <- object$sources
  xs <- new_data[[object$columns[1]]]
  ys <- new_data[[object$columns[2]]]
  s <- vapply(seq_along(xs), function(i) {
    d <- sqrt((src$x - xs[i])^2 + (src$y - ys[i])^2)
    sum((exp(-object$alpha * d) * src$weight)[d > 0])
  }, numeric(1))
  new_data$connectivity <- s
  tibble::as_tibble(new_data)
}

#' @export
print.step_pop_connectivity <- function(x, width = max(20, options()$width - 35), ...) {
  recipes::print_step(x$columns, x$terms, x$trained, "Patch connectivity from ", width)
  invisible(x)
}

#' @rdname step_pop_connectivity
#' @param x A step object.
#' @exportS3Method generics::tidy
tidy.step_pop_connectivity <- function(x, ...) {
  terms <- if (recipes::is_trained(x)) unname(x$columns) else recipes::sel2char(x$terms)
  n_src <- if (recipes::is_trained(x)) nrow(x$sources) else NA_integer_
  tibble::tibble(terms = terms, n_sources = rep(n_src, length(terms)), id = x$id)
}

#' Packages required by tidypopr recipe steps
#'
#' @param x A recipe step.
#' @param ... Not used.
#' @return A character vector of package names.
#' @keywords internal
#' @name required_pkgs.tidypopr
NULL

#' @rdname required_pkgs.tidypopr
#' @exportS3Method generics::required_pkgs
required_pkgs.step_pop_growth_rate <- function(x, ...) "tidypopr"

#' @rdname required_pkgs.tidypopr
#' @exportS3Method generics::required_pkgs
required_pkgs.step_pop_density_lags <- function(x, ...) "tidypopr"

#' @rdname required_pkgs.tidypopr
#' @exportS3Method generics::required_pkgs
required_pkgs.step_pop_connectivity <- function(x, ...) "tidypopr"
