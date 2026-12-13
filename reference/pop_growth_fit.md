# Fit unstructured population growth models

`pop_growth_fit()` fits one or more classic models of population growth
to a census time series by least squares on the per-capita (log) growth
rate, \\r_t = \log(N\_{t+\Delta t} / N_t)\\. Unequal intervals \\\Delta
t\\ are allowed: they are handled exactly for the exponential, Gompertz
and Beverton-Holt models and by scaling the one-step rate for the
others. When several models are given, they are ranked by AICc within
each series.

## Usage

``` r
pop_growth_fit(.data, time, n, model = "logistic", .by = NULL)
```

## Arguments

- .data:

  A data frame or tibble with one row per census.

- time, n:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Columns with the census time and the abundance (counts, densities or
  an index).

- model:

  One or more of `"exponential"`, `"logistic"`, `"gompertz"`,
  `"theta_logistic"`, `"ricker"` and `"beverton_holt"`.

- .by:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional columns identifying separate series.

## Value

A `<pop_result>` with one row per series and model, with columns
`model`, `r`, `K`, `theta`, `sigma` (residual standard deviation of the
growth rate), `n_obs`, `loglik`, `aicc`, `delta_aicc` and `weight`
(Akaike weight). Use
[tidy()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
for standard errors and
[augment()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
for fitted growth rates.

## Details

The models, on the scale of the expected log growth rate over one time
unit, are:

- `"exponential"`: \\r\\.

- `"logistic"`: the discrete logistic, \\\log\[1 + r(1 - N/K)\]\\ (May,
  1974).

- `"gompertz"`: \\(1 - e^{-r})(\log K - \log N)\\.

- `"theta_logistic"`: \\r\[1 - (N/K)^\theta\]\\ (Gilpin and Ayala,
  1973).

- `"ricker"`: \\r(1 - N/K)\\ (Ricker, 1954).

- `"beverton_holt"`: \\r - \log\[1 + (e^r - 1) N / K\]\\ (Beverton and
  Holt, 1957), which is also the exact one-step solution of the
  continuous-time logistic equation.

This is a process-error fit. For data with marked sampling error, see
[`pop_gompertz_ss()`](https://tidypopr.in4metrix.dev/reference/pop_gompertz_ss.md).

## References

May, R. M. (1974). Biological populations with nonoverlapping
generations: stable points, stable cycles, and chaos. *Science*, 186,
645-647.
[doi:10.1126/science.186.4164.645](https://doi.org/10.1126/science.186.4164.645)

Ricker, W. E. (1954). Stock and recruitment. *Journal of the Fisheries
Research Board of Canada*, 11, 559-623.
[doi:10.1139/f54-039](https://doi.org/10.1139/f54-039)

Gilpin, M. E. and Ayala, F. J. (1973). Global models of growth and
competition. *PNAS*, 70, 3590-3593.
[doi:10.1073/pnas.70.12.3590](https://doi.org/10.1073/pnas.70.12.3590)

Burnham, K. P. and Anderson, D. R. (2002). *Model Selection and
Multimodel Inference*. 2nd edition. Springer.

## See also

Other growth:
[`pop_density_test()`](https://tidypopr.in4metrix.dev/reference/pop_density_test.md),
[`pop_gompertz_ss()`](https://tidypopr.in4metrix.dev/reference/pop_gompertz_ss.md),
[`pop_growth_sim()`](https://tidypopr.in4metrix.dev/reference/pop_growth_sim.md)

## Examples

``` r
fits <- pop_growth_fit(lynx_hudson, year, trappings,
                       model = c("exponential", "ricker", "gompertz", "theta_logistic"))
fits
#> # A pop_result: growth: 4 x 10
#>   model               r     K  theta sigma n_obs loglik  aicc delta_aicc  weight
#>   <chr>           <dbl> <dbl>  <dbl> <dbl> <int>  <dbl> <dbl>      <dbl>   <dbl>
#> 1 exponential    0.0224   NA  NA     0.825   113  -139.  281.     10.0   0.00313
#> 2 ricker         0.268  1661. NA     0.785   113  -133.  272.      0.880 0.300  
#> 3 gompertz       0.230   882. NA     0.782   113  -133.  271.      0     0.467  
#> 4 theta_logistic 0.674  1140.  0.351 0.780   113  -132.  273.      1.42  0.230  
tidy(fits)
#> # A tibble: 8 × 6
#>   model          term   estimate std.error conf.low conf.high
#>   <chr>          <chr>     <dbl>     <dbl>    <dbl>     <dbl>
#> 1 exponential    r        0.0224    0.0776  -0.130      0.175
#> 2 ricker         r        0.268     0.103    0.0664     0.469
#> 3 ricker         K     1661.      460.     759.      2563.   
#> 4 gompertz       r        0.230     0.0725   0.0885     0.373
#> 5 gompertz       K      882.      316.     262.      1502.   
#> 6 theta_logistic r        0.674     0.768   -0.832      2.18 
#> 7 theta_logistic K     1140.      490.     180.      2100.   
#> 8 theta_logistic theta    0.351     0.434   -0.500      1.20 
```
