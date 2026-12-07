# Eco-evolutionary dynamics: adaptation to a moving optimum.

#' Critical rate of environmental change
#'
#' `pop_critical_rate()` gives the fastest steady rate of change in the
#' optimum phenotype that a population can track without declining, from
#' the quantitative genetic model of Lynch and Lande (1993) and Buerger and
#' Lynch (1995). With Gaussian stabilising selection of width
#' \eqn{\omega^2}, phenotypic variance \eqn{\sigma^2}, heritability
#' \eqn{h^2} and intrinsic growth rate \eqn{r_0},
#' \deqn{k_c = h^2 \sigma^2 \sqrt{\frac{2 r_0 + \log[\omega^2 / (\omega^2 + \sigma^2)]}
#'   {\omega^2 + \sigma^2}}}
#' Faster change makes the lag behind the optimum, and the resulting
#' fitness load, too large for the population to replace itself.
#'
#' @param r0 Intrinsic (maximum) log growth rate per generation.
#' @param h2 Heritability.
#' @param var_p Phenotypic variance \eqn{\sigma^2}.
#' @param omega2 Width of stabilising selection \eqn{\omega^2}.
#'
#' @return A numeric vector of critical rates (phenotypic units per
#'   generation); `0` where the standing load alone prevents growth.
#' @references Lynch, M. and Lande, R. (1993). Evolution and extinction in
#'   response to environmental change. In *Biotic Interactions and Global
#'   Change* (eds P. Kareiva, J. Kingsolver and R. Huey), pp. 234-250.
#'   Sinauer, Sunderland.
#'
#'   Buerger, R. and Lynch, M. (1995). Evolution and extinction in a
#'   changing environment: a quantitative-genetic analysis. *Evolution*,
#'   49, 151-163. \doi{10.1111/j.1558-5646.1995.tb05967.x}
#' @family eco-evolutionary dynamics
#' @export
#' @examples
#' pop_critical_rate(r0 = 0.5, h2 = c(0.1, 0.3, 0.6), var_p = 1, omega2 = 10)
pop_critical_rate <- function(r0, h2, var_p, omega2) {
  if (!is.numeric(r0) || !is.numeric(h2) || !is.numeric(var_p) || !is.numeric(omega2)) {
    cli::cli_abort("All arguments must be numeric.")
  }
  if (any(h2 < 0 | h2 > 1) || any(var_p <= 0) || any(omega2 <= 0)) {
    cli::cli_abort("{.arg h2} must lie in [0, 1]; variances must be positive.")
  }
  num <- 2 * r0 + log(omega2 / (omega2 + var_p))
  # Recycle every argument so that any of them can be a vector.
  h2 * var_p * sqrt(pmax(num, 0) / (omega2 + var_p))
}

#' Eco-evolutionary simulation with a moving optimum
#'
#' `pop_eco_evo_sim()` couples evolution of a quantitative trait to
#' population dynamics (Lynch and Lande, 1993; Gomulkiewicz and Holt,
#' 1995). The optimum moves by `rate` each generation (plus optional
#' Gaussian noise). The mean phenotype responds by the breeder's equation,
#' \eqn{\Delta\bar z = h^2 \sigma^2 (\theta_t - \bar z)/(\omega^2 + \sigma^2)},
#' and mean fitness
#' \eqn{\bar W = \sqrt{\omega^2/(\omega^2 + \sigma^2)}
#'   \exp[-(\bar z - \theta_t)^2 / 2(\omega^2 + \sigma^2)]}
#' scales a Ricker growth rate, with Poisson demographic stochasticity.
#' This shows evolutionary rescue: populations persist if adaptation
#' keeps up with the optimum (see [pop_critical_rate()]).
#'
#' @param n0 Starting population size.
#' @param generations Number of generations.
#' @param r0 Intrinsic log growth rate of a perfectly adapted population.
#' @param K Carrying capacity.
#' @param h2,var_p,omega2 Heritability, phenotypic variance and width of
#'   stabilising selection.
#' @param rate Change in the optimum per generation.
#' @param sd_optimum Standard deviation of random fluctuations in the
#'   optimum.
#' @param z0 Starting mean phenotype (the optimum starts at 0).
#' @param nsim Number of replicate simulations.
#'
#' @return A tibble with columns `sim`, `generation`, `n`, `z_mean`,
#'   `optimum`, `lag` and `mean_fitness`.
#' @references Gomulkiewicz, R. and Holt, R. D. (1995). When does evolution
#'   by natural selection prevent extinction? *Evolution*, 49, 201-207.
#'   \doi{10.1111/j.1558-5646.1995.tb05971.x}
#'
#'   Lynch, M. and Lande, R. (1993). Evolution and extinction in response
#'   to environmental change. In *Biotic Interactions and Global Change*
#'   (eds P. Kareiva, J. Kingsolver and R. Huey), pp. 234-250. Sinauer,
#'   Sunderland.
#' @family eco-evolutionary dynamics
#' @export
#' @examples
#' set.seed(2)
#' kc <- pop_critical_rate(r0 = 0.5, h2 = 0.4, var_p = 1, omega2 = 10)
#' slow <- pop_eco_evo_sim(rate = 0.5 * kc, generations = 100, nsim = 10)
#' fast <- pop_eco_evo_sim(rate = 2 * kc, generations = 100, nsim = 10)
#' c(slow = mean(slow$n[slow$generation == 100] > 0),
#'   fast = mean(fast$n[fast$generation == 100] > 0))
pop_eco_evo_sim <- function(n0 = 500, generations = 100, r0 = 0.5, K = 1000, h2 = 0.4,
                            var_p = 1, omega2 = 10, rate = 0.05, sd_optimum = 0, z0 = 0,
                            nsim = 1) {
  check_positive_number(n0)
  check_whole_number(generations)
  check_positive_number(K)
  check_probability(h2)
  check_positive_number(var_p)
  check_positive_number(omega2)
  check_positive_number(sd_optimum, allow_zero = TRUE)
  check_whole_number(nsim)
  vs <- omega2 + var_p
  sims <- lapply(seq_len(nsim), function(s) {
    n <- z <- theta <- w <- numeric(generations + 1L)
    n[1] <- n0
    z[1] <- z0
    theta[1] <- 0
    w[1] <- sqrt(omega2 / vs) * exp(-(z0^2) / (2 * vs))
    for (t in seq_len(generations)) {
      theta[t + 1L] <- theta[t] + rate + stats::rnorm(1, 0, sd_optimum)
      lag <- z[t] - theta[t + 1L]
      w[t + 1L] <- sqrt(omega2 / vs) * exp(-lag^2 / (2 * vs))
      growth <- r0 * (1 - n[t] / K) + log(w[t + 1L])
      n[t + 1L] <- if (n[t] > 0) stats::rpois(1, n[t] * exp(growth)) else 0
      z[t + 1L] <- z[t] + h2 * var_p * (theta[t + 1L] - z[t]) / vs
    }
    tibble::tibble(sim = s, generation = 0:generations, n = n, z_mean = z, optimum = theta,
                   lag = z - theta, mean_fitness = w)
  })
  vctrs::vec_rbind(!!!sims)
}
