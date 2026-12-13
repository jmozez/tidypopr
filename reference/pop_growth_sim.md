# Simulate unstructured population growth

`pop_growth_sim()` projects one of the models in
[`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md)
forward in time, with optional log-normal environmental noise (process
error) and Poisson or log-normal observation error.

## Usage

``` r
pop_growth_sim(
  model = "ricker",
  n0 = 10,
  years = 50,
  r = 0.5,
  K = 100,
  theta = 1,
  sigma = 0,
  obs = c("none", "poisson", "lognormal"),
  tau = 0.1,
  nsim = 1
)
```

## Arguments

- model:

  One of the models in
  [`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md).

- n0:

  Starting abundance.

- years:

  Number of time steps to project.

- r, K, theta:

  Model parameters (as in
  [`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md)).

- sigma:

  Standard deviation of the log-normal process noise.

- obs:

  Observation model: `"none"`, `"poisson"` or `"lognormal"`.

- tau:

  Standard deviation of log-normal observation error.

- nsim:

  Number of replicate trajectories.

## Value

A tibble with columns `sim`, `time`, `n` (true abundance) and, when
`obs` is not `"none"`, `observed`.

## See also

Other growth:
[`pop_density_test()`](https://tidypopr.in4metrix.dev/reference/pop_density_test.md),
[`pop_gompertz_ss()`](https://tidypopr.in4metrix.dev/reference/pop_gompertz_ss.md),
[`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md)

## Examples

``` r
set.seed(1)
pop_growth_sim("ricker", n0 = 10, years = 30, r = 1.2, K = 100, sigma = 0.1)
#> # A tibble: 31 × 3
#>      sim  time     n
#>    <int> <int> <dbl>
#>  1     1     0  10  
#>  2     1     1  27.7
#>  3     1     2  67.1
#>  4     1     3  91.6
#>  5     1     4 119. 
#>  6     1     5  98.0
#>  7     1     6  92.5
#>  8     1     7 106. 
#>  9     1     8 106. 
#> 10     1     9 104. 
#> # ℹ 21 more rows
```
