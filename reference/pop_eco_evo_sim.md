# Eco-evolutionary simulation with a moving optimum

`pop_eco_evo_sim()` couples evolution of a quantitative trait to
population dynamics (Lynch and Lande, 1993; Gomulkiewicz and Holt,
1995). The optimum moves by `rate` each generation (plus optional
Gaussian noise). The mean phenotype responds by the breeder's equation,
\\\Delta\bar z = h^2 \sigma^2 (\theta_t - \bar z)/(\omega^2 +
\sigma^2)\\, and mean fitness \\\bar W = \sqrt{\omega^2/(\omega^2 +
\sigma^2)} \exp\[-(\bar z - \theta_t)^2 / 2(\omega^2 + \sigma^2)\]\\
scales a Ricker growth rate, with Poisson demographic stochasticity.
This shows evolutionary rescue: populations persist if adaptation keeps
up with the optimum (see
[`pop_critical_rate()`](https://tidypopr.in4metrix.dev/reference/pop_critical_rate.md)).

## Usage

``` r
pop_eco_evo_sim(
  n0 = 500,
  generations = 100,
  r0 = 0.5,
  K = 1000,
  h2 = 0.4,
  var_p = 1,
  omega2 = 10,
  rate = 0.05,
  sd_optimum = 0,
  z0 = 0,
  nsim = 1
)
```

## Arguments

- n0:

  Starting population size.

- generations:

  Number of generations.

- r0:

  Intrinsic log growth rate of a perfectly adapted population.

- K:

  Carrying capacity.

- h2, var_p, omega2:

  Heritability, phenotypic variance and width of stabilising selection.

- rate:

  Change in the optimum per generation.

- sd_optimum:

  Standard deviation of random fluctuations in the optimum.

- z0:

  Starting mean phenotype (the optimum starts at 0).

- nsim:

  Number of replicate simulations.

## Value

A tibble with columns `sim`, `generation`, `n`, `z_mean`, `optimum`,
`lag` and `mean_fitness`.

## References

Gomulkiewicz, R. and Holt, R. D. (1995). When does evolution by natural
selection prevent extinction? *Evolution*, 49, 201-207.
[doi:10.1111/j.1558-5646.1995.tb05971.x](https://doi.org/10.1111/j.1558-5646.1995.tb05971.x)

Lynch, M. and Lande, R. (1993). Evolution and extinction in response to
environmental change. In *Biotic Interactions and Global Change* (eds P.
Kareiva, J. Kingsolver and R. Huey), pp. 234-250. Sinauer, Sunderland.

## See also

Other eco-evolutionary dynamics:
[`pop_critical_rate()`](https://tidypopr.in4metrix.dev/reference/pop_critical_rate.md)

## Examples

``` r
set.seed(2)
kc <- pop_critical_rate(r0 = 0.5, h2 = 0.4, var_p = 1, omega2 = 10)
slow <- pop_eco_evo_sim(rate = 0.5 * kc, generations = 100, nsim = 10)
fast <- pop_eco_evo_sim(rate = 2 * kc, generations = 100, nsim = 10)
c(slow = mean(slow$n[slow$generation == 100] > 0),
  fast = mean(fast$n[fast$generation == 100] > 0))
#> slow fast 
#>    1    0 
```
