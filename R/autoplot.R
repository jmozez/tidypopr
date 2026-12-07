# ggplot2 autoplot() methods.

#' Plot tidypopr results
#'
#' `autoplot()` draws a standard plot for each kind of result: growth
#' rate against density with fitted curves, smoothed state-space
#' trajectories, extinction risk curves, LTRE heat maps,
#' IPM kernels, detection functions,
#' Wright-Fisher trajectories, pairwise differentiation, isolation by
#' distance, Kobe plots for surplus production, Jolly-Seber and robust
#' design abundance and bottleneck heterozygosity. For a [pop_mpm()] it
#' draws the matrices as heat maps.
#'
#' @param object A `<pop_result>` or `<pop_mpm>`.
#' @param ... Not used.
#'
#' @return A ggplot object.
#' @name autoplot.pop_result
#' @examples
#' fit <- pop_growth_fit(lynx_hudson, year, trappings, model = c("ricker", "gompertz"))
#' autoplot(fit)
#' autoplot(mpm_classics[1:2, ])
NULL

facet_keys <- function(p, by) {
  if (length(by) == 0L) {
    return(p)
  }
  p + ggplot2::facet_wrap(ggplot2::vars(!!!rlang::syms(by)), scales = "free")
}

matrix_long <- function(mats, labels) {
  rows <- lapply(seq_along(mats), function(i) {
    m <- mats[[i]]
    nm <- stage_names(m)
    grid <- expand.grid(to = seq_along(nm), from = seq_along(nm))
    tibble::tibble(matrix = labels[i], from = factor(nm[grid$from], levels = nm),
                   to = factor(nm[grid$to], levels = rev(nm)),
                   value = m[cbind(grid$to, grid$from)])
  })
  vctrs::vec_rbind(!!!rows)
}

#' @rdname autoplot.pop_result
#' @exportS3Method ggplot2::autoplot
autoplot.pop_mpm <- function(object, ...) {
  meta <- pop_meta(object)
  labels <- paste("row", seq_len(nrow(object)))
  d <- matrix_long(object[[meta$matrix_col]], labels)
  d$value[d$value == 0] <- NA
  ggplot2::ggplot(d, ggplot2::aes(.data$from, .data$to, fill = .data$value)) +
    ggplot2::geom_tile(colour = "white") +
    ggplot2::scale_fill_viridis_c(trans = "log10", na.value = "grey95") +
    ggplot2::facet_wrap(ggplot2::vars(.data$matrix), scales = "free") +
    ggplot2::labs(x = "From stage", y = "To stage", fill = "Rate") +
    ggplot2::theme_minimal() +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 45, hjust = 1))
}

#' @rdname autoplot.pop_result
#' @exportS3Method ggplot2::autoplot
autoplot.pop_result <- function(object, ...) {
  meta <- pop_meta(object)
  by <- meta$by %||% character()
  theme <- ggplot2::theme_minimal()
  switch(meta$analysis,
    growth = {
      d <- augment(object)
      p <- ggplot2::ggplot(d, ggplot2::aes(.data$n, .data$growth_rate)) +
        ggplot2::geom_point(data = d[!duplicated(d[c(by, "time")]), , drop = FALSE],
                            colour = "grey40") +
        ggplot2::geom_line(ggplot2::aes(y = .data$.fitted, colour = .data$model),
                           linewidth = 0.8) +
        ggplot2::geom_hline(yintercept = 0, linetype = 2) +
        ggplot2::labs(x = "Abundance N[t]", y = "log(N[t+1] / N[t])", colour = "Model") +
        theme
      facet_keys(p, by)
    },
    gompertz_ss = {
      d <- augment(object)
      p <- ggplot2::ggplot(d, ggplot2::aes(.data$time)) +
        ggplot2::geom_ribbon(ggplot2::aes(ymin = exp(log(.data$.fitted) - 1.96 * .data$.se_log),
                                          ymax = exp(log(.data$.fitted) + 1.96 * .data$.se_log)),
                             fill = "steelblue", alpha = 0.2) +
        ggplot2::geom_line(ggplot2::aes(y = .data$.fitted), colour = "steelblue") +
        ggplot2::geom_point(ggplot2::aes(y = .data$n), na.rm = TRUE) +
        ggplot2::scale_y_log10() +
        ggplot2::labs(x = "Time", y = "Abundance (smoothed)") + theme
      facet_keys(p, by)
    },
    pva_matrix = {
      d <- augment(object)
      p <- ggplot2::ggplot(d, ggplot2::aes(.data$time, .data$risk)) +
        ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$.lower, ymax = .data$.upper),
                             fill = "firebrick", alpha = 0.2) +
        ggplot2::geom_line(colour = "firebrick") +
        ggplot2::coord_cartesian(ylim = c(0, 1)) +
        ggplot2::labs(x = "Years", y = "Cumulative quasi-extinction probability") + theme
      facet_keys(p, by)
    },
    ltre = {
      d <- tibble::as_tibble(strip_pop(object))
      fill <- "contribution"
      lv <- unique(c(d$from, d$to))
      d$from <- factor(d$from, levels = lv)
      d$to <- factor(d$to, levels = rev(lv))
      p <- ggplot2::ggplot(d, ggplot2::aes(.data$from, .data$to, fill = .data[[fill]])) +
        ggplot2::geom_tile(colour = "white") +
        ggplot2::labs(x = "From stage", y = "To stage", fill = fill) + theme +
        ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 45, hjust = 1))
      p <- p + ggplot2::scale_fill_gradient2()
      if (length(unique(d$.row)) > 1L) p <- p + ggplot2::facet_wrap(ggplot2::vars(.data$.row))
      p
    },
    ipm = {
      m <- object$matrix[[1]]
      mesh <- object$mesh[[1]]
      d <- expand.grid(to = mesh, from = mesh)
      d$value <- as.vector(m)
      ggplot2::ggplot(d, ggplot2::aes(.data$from, .data$to, fill = .data$value)) +
        ggplot2::geom_raster() + ggplot2::scale_fill_viridis_c() +
        ggplot2::geom_abline(linetype = 2, colour = "white") +
        ggplot2::labs(x = "Size at t", y = "Size at t + 1", fill = "Kernel") + theme
    },
    distance = {
      x <- meta$x
      w <- meta$w
      grid <- seq(0, w, length.out = 200)
      curves <- vctrs::vec_rbind(!!!lapply(meta$fits, function(f) {
        g <- detect_fun(f$key, grid, f$par)
        dens <- if (meta$transect == "line") g / f$mu else 2 * pi * grid * g / f$mu
        tibble::tibble(key = f$key, distance = grid, density = dens)
      }))
      ggplot2::ggplot(tibble::tibble(distance = x), ggplot2::aes(.data$distance)) +
        ggplot2::geom_histogram(ggplot2::aes(y = ggplot2::after_stat(density)),
                                breaks = seq(0, w, length.out = 13), fill = "grey80",
                                colour = "white") +
        ggplot2::geom_line(data = curves, ggplot2::aes(y = .data$density, colour = .data$key),
                           linewidth = 0.8) +
        ggplot2::labs(x = "Distance", y = "Probability density", colour = "Key") + theme
    },
    wright_fisher = {
      d <- tibble::as_tibble(strip_pop(object))
      ggplot2::ggplot(d, ggplot2::aes(.data$generation, .data$p, group = .data$sim)) +
        ggplot2::geom_line(alpha = 0.5, colour = "steelblue") +
        ggplot2::coord_cartesian(ylim = c(0, 1)) +
        ggplot2::labs(x = "Generation", y = "Allele frequency") + theme
    },
    pairwise = {
      d <- tibble::as_tibble(strip_pop(object))
      d2 <- vctrs::vec_rbind(d, tibble::tibble(pop1 = d$pop2, pop2 = d$pop1, stat = d$stat,
                                               value = d$value))
      ggplot2::ggplot(d2, ggplot2::aes(.data$pop1, .data$pop2, fill = .data$value)) +
        ggplot2::geom_tile(colour = "white") + ggplot2::scale_fill_viridis_c() +
        ggplot2::labs(x = NULL, y = NULL, fill = d$stat[1]) + theme +
        ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 45, hjust = 1))
    },
    ibd = {
      d <- augment(object)
      p <- ggplot2::ggplot(d, ggplot2::aes(.data$distance, .data$response)) +
        ggplot2::geom_point(alpha = 0.6) +
        ggplot2::geom_line(ggplot2::aes(y = .data$.fitted), colour = "firebrick") +
        ggplot2::labs(x = "Geographic distance", y = object$stat[1]) + theme
      if (isTRUE(meta$log_distance)) p <- p + ggplot2::scale_x_log10()
      p
    },
    surplus_production = {
      d <- augment(object)
      ggplot2::ggplot(d, ggplot2::aes(.data$b_ratio, .data$f_ratio)) +
        ggplot2::annotate("rect", xmin = -Inf, xmax = 1, ymin = 1, ymax = Inf,
                          fill = "firebrick", alpha = 0.2) +
        ggplot2::annotate("rect", xmin = 1, xmax = Inf, ymin = -Inf, ymax = 1,
                          fill = "forestgreen", alpha = 0.2) +
        ggplot2::geom_path(colour = "grey40") +
        ggplot2::geom_point(ggplot2::aes(colour = .data$time)) +
        ggplot2::geom_hline(yintercept = 1, linetype = 2) +
        ggplot2::geom_vline(xintercept = 1, linetype = 2) +
        ggplot2::labs(x = "B / B[MSY]", y = "F / F[MSY]", colour = "Year") + theme
    },
    jolly_seber = ,
    robust_design = {
      d <- tibble::as_tibble(strip_pop(object))
      xcol <- if (meta$analysis == "jolly_seber") "occasion" else "primary"
      lo <- if ("N_low" %in% names(d)) "N_low" else "N"
      hi <- if ("N_high" %in% names(d)) "N_high" else "N"
      ggplot2::ggplot(d, ggplot2::aes(.data[[xcol]], .data$N)) +
        ggplot2::geom_pointrange(ggplot2::aes(ymin = .data[[lo]], ymax = .data[[hi]]),
                                 na.rm = TRUE) +
        ggplot2::geom_line(na.rm = TRUE) +
        ggplot2::labs(x = tools_title(xcol), y = "Abundance") + theme
    },
    bottleneck = {
      d <- augment(object)
      ggplot2::ggplot(d, ggplot2::aes(.data$heq_mean, .data$he, colour = .data$pop)) +
        ggplot2::geom_abline(linetype = 2) + ggplot2::geom_point() +
        ggplot2::labs(x = "Equilibrium heterozygosity (Heq)", y = "Expected heterozygosity (He)",
                      colour = "Population") + theme
    },
    cli::cli_abort("{.fn autoplot} is not available for {.val {meta$analysis}} results.")
  )
}

tools_title <- function(x) {
  paste0(toupper(substring(x, 1, 1)), substring(x, 2))
}
