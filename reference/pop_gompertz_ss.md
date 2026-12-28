# Gompertz state-space model with process and observation error

`pop_gompertz_ss()` fits the stochastic Gompertz state-space model of
Dennis et al. (2006) by maximum likelihood with the Kalman filter. On
the log scale, \\X_t = a + c X\_{t-1} + E_t\\ with process noise \\E_t
\sim N(0, \sigma^2)\\, and the observed log abundance is \\Y_t = X_t +
F_t\\ with sampling error \\F_t \sim N(0, \tau^2)\\. The strength of
density dependence is \\1 - c\\ (0 means none) and the stationary mean
abundance is \\\exp\[a / (1 - c)\]\\. Missing years are allowed.
Smoothed abundances are returned by
[augment()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md).

## Usage

``` r
pop_gompertz_ss(.data, time, n, obs_error = TRUE, .by = NULL)
```

## Arguments

- .data:

  A data frame or tibble with one row per census.

- time, n:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Columns with the census time and the abundance (counts, densities or
  an index).

- obs_error:

  Estimate observation error? `FALSE` fits the process-error-only model
  (\\\tau = 0\\).

- .by:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional columns identifying separate series.

## Value

A `<pop_result>` with one row per series and columns `a`, `c`, `sigma`,
`tau`, `density_dependence` (\\1 - c\\), `stationary_mean`, `loglik`,
`aic` and `n_obs`.
[tidy()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
gives standard errors on the working scale back-transformed to
confidence limits.

## References

Dennis, B., Ponciano, J. M., Lele, S. R., Taper, M. L. and Staples, D.
F. (2006). Estimating density dependence, process noise, and observation
error. *Ecological Monographs*, 76, 323-341.
[doi:10.1890/0012-9615(2006)76\[323:EDDPNA\]2.0.CO;2](https://doi.org/10.1890/0012-9615%282006%2976%5B323%3AEDDPNA%5D2.0.CO%3B2)

## See also

Other growth:
[`pop_density_test()`](https://tidypopr.in4metrix.dev/reference/pop_density_test.md),
[`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md),
[`pop_growth_sim()`](https://tidypopr.in4metrix.dev/reference/pop_growth_sim.md)

## Examples

``` r
fit <- pop_gompertz_ss(lynx_hudson, year, trappings)
fit
#> # A pop_result: gompertz_ss: 1 x 9
#>       a     c sigma      tau density_dependence stationary_mean loglik   aic
#>   <dbl> <dbl> <dbl>    <dbl>              <dbl>           <dbl>  <dbl> <dbl>
#> 1  1.39 0.792 0.781 0.000436              0.208            810.  -134.  276.
#> # ℹ 1 more variable: n_obs <int>
tidy(fit)
#> # A tibble: 4 × 4
#>   term  estimate  conf.low conf.high
#>   <chr>    <dbl>     <dbl>     <dbl>
#> 1 a     1.39     6.38e-  1 2.15e+  0
#> 2 c     0.792    6.52e-  1 8.80e-  1
#> 3 sigma 0.781    6.86e-  1 8.90e-  1
#> 4 tau   0.000436 5.60e-109 3.39e+101
```
