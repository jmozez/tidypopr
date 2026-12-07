# Internal validation and helper functions built on cli, rlang and vctrs.

check_data_frame <- function(x, arg = rlang::caller_arg(x), call = rlang::caller_env()) {
  if (!is.data.frame(x)) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must be a data frame or tibble.",
        "x" = "You supplied {.obj_type_friendly {x}}."
      ),
      call = call
    )
  }
  invisible(x)
}

# Resolve a tidyselect specification that must pick exactly one column.
select_one <- function(.data, col, arg, call = rlang::caller_env()) {
  quo <- rlang::enquo(col)
  if (rlang::quo_is_missing(quo) || rlang::quo_is_null(quo)) {
    cli::cli_abort("{.arg {arg}} must name a column of {.arg .data}.", call = call)
  }
  loc <- tidyselect::eval_select(quo, .data, allow_rename = FALSE, error_call = call)
  if (length(loc) != 1L) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must select exactly one column.",
        "x" = "It selected {length(loc)} column{?s}."
      ),
      call = call
    )
  }
  names(loc)
}

# Resolve an optional single column; NULL gives NULL.
select_optional <- function(.data, col, arg, call = rlang::caller_env()) {
  quo <- rlang::enquo(col)
  if (rlang::quo_is_missing(quo) || rlang::quo_is_null(quo)) {
    return(NULL)
  }
  select_one(.data, !!quo, arg = arg, call = call)
}

# Resolve zero or more grouping columns.
select_by <- function(.data, by, call = rlang::caller_env()) {
  quo <- rlang::enquo(by)
  if (rlang::quo_is_missing(quo) || rlang::quo_is_null(quo)) {
    return(character())
  }
  names(tidyselect::eval_select(quo, .data, allow_rename = FALSE, error_call = call))
}

check_numeric_col <- function(.data, col, arg, call = rlang::caller_env()) {
  val <- .data[[col]]
  if (!is.numeric(val)) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must be a numeric column.",
        "x" = "Column {.field {col}} is {.obj_type_friendly {val}}."
      ),
      call = call
    )
  }
  invisible(as.numeric(val))
}

check_positive_number <- function(x, arg = rlang::caller_arg(x), call = rlang::caller_env(),
                                  allow_zero = FALSE) {
  ok <- is.numeric(x) && length(x) == 1L && !is.na(x) && is.finite(x) &&
    (x > 0 || (allow_zero && x == 0))
  if (!ok) {
    what <- if (allow_zero) "a single non-negative number" else "a single positive number"
    cli::cli_abort(paste0("{.arg {arg}} must be ", what, "."), call = call)
  }
  invisible(x)
}

check_probability <- function(x, arg = rlang::caller_arg(x), call = rlang::caller_env(),
                              open = FALSE) {
  ok <- is.numeric(x) && length(x) == 1L && !is.na(x) &&
    if (open) x > 0 && x < 1 else x >= 0 && x <= 1
  if (!ok) {
    range <- if (open) "strictly between 0 and 1" else "between 0 and 1"
    cli::cli_abort(paste0("{.arg {arg}} must be a single number ", range, "."), call = call)
  }
  invisible(x)
}

check_whole_number <- function(x, arg = rlang::caller_arg(x), call = rlang::caller_env(),
                               min = 1) {
  ok <- is.numeric(x) && length(x) == 1L && !is.na(x) && x == round(x) && x >= min
  if (!ok) {
    cli::cli_abort("{.arg {arg}} must be a whole number of at least {min}.", call = call)
  }
  invisible(as.integer(x))
}

check_level <- function(level, call = rlang::caller_env()) {
  check_probability(level, arg = "level", call = call, open = TRUE)
}

check_square_matrix <- function(m, arg = "matrix", call = rlang::caller_env()) {
  ok <- is.matrix(m) && is.numeric(m) && nrow(m) == ncol(m) && nrow(m) >= 1L &&
    all(is.finite(m)) && all(m >= 0)
  if (!ok) {
    cli::cli_abort(
      "Every {.arg {arg}} must be a square, non-negative numeric matrix with no missing values.",
      call = call
    )
  }
  invisible(m)
}

# Split row indices by key columns using vctrs.
split_rows <- function(.data, by) {
  n <- nrow(.data)
  if (length(by) == 0L) {
    return(list(key = tibble::new_tibble(list(), nrow = 1L), rows = list(seq_len(n))))
  }
  sp <- vctrs::vec_split(seq_len(n), tibble::as_tibble(.data)[by])
  list(key = tibble::as_tibble(sp$key), rows = sp$val)
}

# Bind the key columns onto per-group result rows.
bind_key <- function(key, rows) {
  out <- vctrs::vec_rbind(!!!rows)
  if (ncol(key) == 0L) {
    return(tibble::as_tibble(out))
  }
  reps <- vapply(rows, nrow, integer(1))
  keys <- vctrs::vec_rep_each(key, reps)
  tibble::as_tibble(vctrs::vec_cbind(keys, out))
}

# Apply `f(rows)` to each group and bind the results with their key.
by_group <- function(.data, by, f) {
  sp <- split_rows(.data, by)
  res <- lapply(sp$rows, function(i) tibble::as_tibble(f(.data[i, , drop = FALSE])))
  bind_key(sp$key, res)
}

z_quantile <- function(level) {
  stats::qnorm(1 - (1 - level) / 2)
}

logit <- function(p) stats::qlogis(p)
expit <- function(x) stats::plogis(x)

# Standard errors from a Hessian, NA when it cannot be inverted.
hessian_se <- function(hess) {
  v <- tryCatch(solve(hess), error = function(e) NULL)
  if (is.null(v)) {
    return(rep(NA_real_, nrow(hess)))
  }
  sqrt(pmax(diag(v), 0))
}

hessian_vcov <- function(hess) {
  k <- nrow(hess)
  v <- tryCatch(solve(hess), error = function(e) NULL)
  if (is.null(v)) {
    return(matrix(NA_real_, k, k))
  }
  v
}

# Numerical Hessian by central differences (used where optim's is unstable).
num_hessian <- function(f, par, eps = 1e-4) {
  k <- length(par)
  h <- matrix(0, k, k)
  step <- eps * pmax(abs(par), 1)
  for (i in seq_len(k)) {
    for (j in i:k) {
      ei <- ej <- numeric(k)
      ei[i] <- step[i]
      ej[j] <- step[j]
      h[i, j] <- (f(par + ei + ej) - f(par + ei - ej) - f(par - ei + ej) +
                    f(par - ei - ej)) / (4 * step[i] * step[j])
      h[j, i] <- h[i, j]
    }
  }
  h
}

# Dominant eigen-analysis of a non-negative square matrix.
dominant_eigen <- function(m) {
  ev <- eigen(m)
  i <- which.max(Re(ev$values))
  lambda <- Re(ev$values[i])
  w <- abs(Re(ev$vectors[, i]))
  w <- w / sum(w)
  evl <- eigen(t(m))
  j <- which.max(Re(evl$values))
  v <- abs(Re(evl$vectors[, j]))
  v <- v / v[which(v > 0)[1]]
  mods <- sort(Mod(ev$values), decreasing = TRUE)
  damping <- if (length(mods) > 1L && mods[2] > 0) mods[1] / mods[2] else Inf
  list(lambda = lambda, w = w, v = v, damping = damping)
}

stage_names <- function(m) {
  nm <- colnames(m)
  if (is.null(nm)) paste0("stage", seq_len(ncol(m))) else nm
}
