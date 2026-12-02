#' Analyse a matrix population model
#'
#' Eigen-analysis of a stage- or age-structured projection matrix
#' (Caswell 2001): the asymptotic population growth rate, the stable stage
#' distribution, reproductive values, the damping ratio, the sensitivity and
#' elasticity of the growth rate to every matrix entry, and, when the
#' fertilities are given, the net reproductive rate and generation time.
#'
#' @param x A square projection matrix, or a data frame with columns `from`,
#'   `to` and `value` (one row per non-zero transition).
#' @param fertility Which entries are fertilities: a matrix of the same size
#'   holding them, or the row numbers that hold them (default the first row,
#'   as in a Leslie matrix). Set to `NULL` to skip `R0` and generation time.
#' @return A `pop_matrix_fit` tibble with one row per stage (`stable` stage
#'   distribution, `reproductive` value, scaled so the first stage is 1).
#'   [glance()] gives `lambda`, `log_lambda`, the `damping_ratio`, `R0` and
#'   `generation_time`; [pop_sensitivity()] the sensitivities and
#'   elasticities; [autoplot()] the elasticities.
#' @references Caswell H (2001). *Matrix Population Models: Construction,
#'   Analysis, and Interpretation*, 2nd edition. Sinauer, Sunderland.
#' @examples
#' fert <- teasel * 0
#' fert[, "flowering"] <- teasel[, "flowering"]
#' fit <- pop_matrix(teasel, fertility = fert)
#' fit
#' glance(fit)
#' pop_sensitivity(fit)
#' @export
pop_matrix <- function(x, fertility = 1) {
  a <- as_projection_matrix(x)
  k <- nrow(a)
  ev <- eigen(a)
  i <- which.max(Re(ev$values))
  lambda <- Re(ev$values[i])
  w <- abs(Re(ev$vectors[, i]))
  w <- w / sum(w)
  evl <- eigen(t(a))
  v <- abs(Re(evl$vectors[, which.max(Re(evl$values))]))
  v <- v / v[1]
  s <- outer(v, w) / sum(v * w)
  e <- s * a / lambda
  mods <- sort(Mod(ev$values), decreasing = TRUE)
  fm <- fertility_matrix(a, fertility)
  r0 <- gt <- NA_real_
  if (!is.null(fm)) {
    u <- a - fm
    nmat <- tryCatch(solve(diag(k) - u), error = function(e) NULL)
    if (!is.null(nmat)) {
      r0 <- max(Re(eigen(fm %*% nmat)$values))
      gt <- if (abs(lambda - 1) > 1e-8 && r0 > 0) log(r0) / log(lambda) else NA_real_
    }
  }
  st <- rownames(a)
  new_pop_tbl(
    tibble::tibble(stage = factor(st, levels = st), stable = w, reproductive = v),
    "pop_matrix_fit",
    matrix = a, sensitivity = s, elasticity = e,
    summary = tibble::tibble(
      lambda = lambda, log_lambda = log(lambda), damping_ratio = mods[1] / mods[2],
      R0 = r0, generation_time = gt, stages = k
    )
  )
}

as_projection_matrix <- function(x) {
  if (is.data.frame(x)) {
    if (!all(c("from", "to", "value") %in% names(x))) {
      cli::cli_abort("A data frame needs columns {.field from}, {.field to} and {.field value}.", call = NULL)
    }
    st <- unique(c(as.character(x$from), as.character(x$to)))
    a <- matrix(0, length(st), length(st), dimnames = list(st, st))
    a[cbind(as.character(x$to), as.character(x$from))] <- x$value
    x <- a
  }
  if (!is.matrix(x) || !is.numeric(x) || nrow(x) != ncol(x)) {
    cli::cli_abort("{.arg x} must be a square numeric matrix.", call = NULL)
  }
  if (any(!is.finite(x)) || any(x < 0)) {
    cli::cli_abort("Matrix entries must be finite and non-negative.", call = NULL)
  }
  if (is.null(rownames(x))) rownames(x) <- colnames(x) %||% paste0("stage", seq_len(nrow(x)))
  colnames(x) <- rownames(x)
  x
}

fertility_matrix <- function(a, fertility) {
  if (is.null(fertility)) return(NULL)
  if (is.matrix(fertility)) {
    if (!identical(dim(fertility), dim(a))) cli::cli_abort("{.arg fertility} must match the matrix size.", call = NULL)
    return(unname(fertility) + 0 * a)
  }
  fm <- a * 0
  fm[fertility, ] <- a[fertility, ]
  fm
}

`%||%` <- function(x, y) if (is.null(x)) y else x

#' @export
glance.pop_matrix_fit <- function(x, ...) attr(x, "summary")

#' Sensitivities and elasticities of a matrix model
#'
#' @param x A [pop_matrix()] result.
#' @return A tibble with one row per non-zero transition: `from`, `to`,
#'   the matrix `value`, its `sensitivity` (the change in the growth rate
#'   per unit change in the entry) and its `elasticity` (the proportional
#'   change; elasticities sum to 1).
#' @examples
#' pop_sensitivity(pop_matrix(teasel))
#' @export
pop_sensitivity <- function(x) {
  if (!inherits(x, "pop_matrix_fit")) x <- pop_matrix(x)
  a <- attr(x, "matrix")
  idx <- which(a > 0, arr.ind = TRUE)
  st <- rownames(a)
  tibble::tibble(
    from = factor(st[idx[, 2]], levels = st), to = factor(st[idx[, 1]], levels = st),
    value = a[idx], sensitivity = attr(x, "sensitivity")[idx], elasticity = attr(x, "elasticity")[idx]
  ) |> dplyr::arrange(dplyr::desc(.data$elasticity))
}

#' @export
autoplot.pop_matrix_fit <- function(object, ...) {
  e <- pop_sensitivity(object)
  ggplot2::ggplot(e, ggplot2::aes(x = .data$from, y = .data$to, fill = .data$elasticity)) +
    ggplot2::geom_tile(colour = "white") +
    ggplot2::geom_text(
      ggplot2::aes(
        label = formatC(.data$elasticity, digits = 2, format = "f"),
        colour = .data$elasticity > 0.6 * max(.data$elasticity)
      ),
      size = 3.2, show.legend = FALSE
    ) +
    ggplot2::scale_colour_manual(values = c(`FALSE` = "grey15", `TRUE` = "white")) +
    ggplot2::scale_fill_viridis_c(option = "mako", direction = -1, begin = 0.15) +
    ggplot2::scale_y_discrete(limits = rev) +
    ggplot2::labs(x = "From stage", y = "To stage", fill = "Elasticity",
      title = sprintf("Population growth rate (lambda) = %.3f", glance(object)$lambda)) +
    ggplot2::theme_minimal(base_size = 11)
}

#' Project a matrix population model
#'
#' Projects a population forward in time. With one matrix the projection is
#' deterministic; with a list of matrices one is drawn at random each year
#' (environmental stochasticity), and the stochastic growth rate is
#' estimated as the mean of the yearly log growth (Tuljapurkar 1990).
#'
#' @param x A projection matrix (see [pop_matrix()]) or a list of them.
#' @param n0 Initial numbers in each stage.
#' @param time Number of time steps.
#' @param prob For a list of matrices, the probability of each (default
#'   equal).
#' @param nsim Number of stochastic runs.
#' @param seed Optional random seed.
#' @return A `pop_projection` tibble with `sim`, `time`, `stage` and `n`.
#'   [glance()] gives the final total and, for stochastic runs, the
#'   stochastic growth rate `log_lambda_s` with a 95% interval.
#' @references Tuljapurkar S (1990). *Population Dynamics in Variable
#'   Environments*. Springer, Berlin.
#' @examples
#' proj <- pop_project(teasel, n0 = c(100, 0, 0, 0, 0, 0), time = 20)
#' autoplot(proj)
#' @export
pop_project <- function(x, n0, time = 50, prob = NULL, nsim = if (is.list(x) && !is.data.frame(x)) 100 else 1,
                        seed = NULL) {
  mats <- if (is.list(x) && !is.data.frame(x)) lapply(x, as_projection_matrix) else list(as_projection_matrix(x))
  k <- nrow(mats[[1]])
  if (length(n0) != k || any(n0 < 0)) {
    cli::cli_abort("{.arg n0} must give a non-negative number for each of the {k} stages.", call = NULL)
  }
  if (!is.null(seed)) {
    old <- if (exists(".Random.seed", globalenv())) get(".Random.seed", globalenv()) else NULL
    on.exit(if (!is.null(old)) assign(".Random.seed", old, globalenv()), add = TRUE)
    set.seed(seed)
  }
  prob <- prob %||% rep(1 / length(mats), length(mats))
  st <- rownames(mats[[1]])
  res <- vector("list", nsim)
  loglam <- numeric(nsim)
  for (s in seq_len(nsim)) {
    n <- matrix(0, time + 1, k)
    n[1, ] <- n0
    lr <- numeric(time)
    for (t in seq_len(time)) {
      a <- mats[[if (length(mats) > 1) sample.int(length(mats), 1, prob = prob) else 1]]
      n[t + 1, ] <- a %*% n[t, ]
      lr[t] <- log(sum(n[t + 1, ]) / sum(n[t, ]))
    }
    loglam[s] <- mean(lr[(min(10, time %/% 2) + 1):time])
    steps <- time
    res[[s]] <- tibble::tibble(sim = s, time = rep(0:steps, k), stage = factor(rep(st, each = steps + 1), levels = st),
      n = as.vector(n))
  }
  out <- dplyr::bind_rows(res)
  tot <- dplyr::summarise(dplyr::filter(out, .data$time == max(.data$time)), total = sum(.data$n), .by = "sim")
  summ <- tibble::tibble(time = time, nsim = nsim, final_total = stats::median(tot$total))
  if (length(mats) > 1) {
    se <- stats::sd(loglam) / sqrt(nsim)
    summ$log_lambda_s <- mean(loglam)
    summ$conf.low <- mean(loglam) - 1.96 * se
    summ$conf.high <- mean(loglam) + 1.96 * se
  }
  new_pop_tbl(out, "pop_projection", summary = summ)
}

#' @export
glance.pop_projection <- function(x, ...) attr(x, "summary")

#' @export
autoplot.pop_projection <- function(object, ...) {
  tot <- dplyr::summarise(tidy(object), n = sum(.data$n), .by = c("sim", "time"))
  if (max(tot$sim) == 1) {
    return(ggplot2::ggplot(tidy(object), ggplot2::aes(.data$time, .data$n, colour = .data$stage)) +
      ggplot2::geom_line(linewidth = 0.9) +
      ggplot2::scale_y_log10() +
      ggplot2::labs(x = "Time", y = "Number (log scale)", colour = "Stage") +
      ggplot2::theme_minimal(base_size = 11))
  }
  ggplot2::ggplot(tot, ggplot2::aes(.data$time, .data$n, group = .data$sim)) +
    ggplot2::geom_line(alpha = 0.25, colour = "#0072B2") +
    ggplot2::scale_y_log10() +
    ggplot2::labs(x = "Time", y = "Total population (log scale)") +
    ggplot2::theme_minimal(base_size = 11)
}
