# Simulate harvest strategies

`pop_harvest_sim()` compares harvest strategies on a stochastic growth
model: a constant quota (a fixed catch each year), constant effort (a
fixed fraction of the stock) and constant escapement (harvest everything
above a target stock size). Growth follows a model from
[`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md)
with log-normal environmental noise; the harvest is taken after growth
each year.

## Usage

``` r
pop_harvest_sim(
  model = "logistic",
  r = 0.5,
  K = 1000,
  theta = 1,
  strategy = c("constant_quota", "constant_effort", "constant_escapement"),
  level,
  n0 = K,
  years = 50,
  sigma = 0,
  nsim = 100
)
```

## Arguments

- model, r, K, theta:

  Growth model and parameters.

- strategy:

  `"constant_quota"`, `"constant_effort"` or `"constant_escapement"`.

- level:

  The quota (catch per year), the harvest fraction (between 0 and 1) or
  the escapement target, depending on `strategy`.

- n0:

  Starting stock size. Defaults to `K`.

- years:

  Number of years.

- sigma:

  Standard deviation of log-normal environmental noise.

- nsim:

  Number of replicate simulations.

## Value

A tibble with columns `sim`, `time`, `n` (stock after harvest) and
`harvest`.

## References

Lande, R., Engen, S. and Saether, B.-E. (1995). Optimal harvesting of
fluctuating populations with a risk of extinction. *American
Naturalist*, 145, 728-745.
[doi:10.1086/285765](https://doi.org/10.1086/285765)

## See also

Other harvesting:
[`pop_msy()`](https://tidypopr.in4metrix.dev/reference/pop_msy.md),
[`pop_surplus_production()`](https://tidypopr.in4metrix.dev/reference/pop_surplus_production.md)

## Examples

``` r
set.seed(3)
quota <- pop_harvest_sim("logistic", r = 0.5, K = 1000, strategy = "constant_quota",
                         level = 110, years = 50, sigma = 0.2, nsim = 50)
escape <- pop_harvest_sim("logistic", r = 0.5, K = 1000, strategy = "constant_escapement",
                          level = 500, years = 50, sigma = 0.2, nsim = 50)
c(quota = mean(quota$n[quota$time == 50] < 1), escapement = mean(escape$n[escape$time == 50] < 1))
#>      quota escapement 
#>       0.56       0.00 
```
