# Maximum sustainable yield

`pop_msy()` finds the maximum sustainable yield (MSY) of a growth model:
the largest annual surplus, \\N e^{r_t(N)} - N\\, over the stock size
\\N\\, together with the stock size that produces it (\\B\_{MSY}\\) and
the corresponding harvest rate. It accepts either parameter values or
the fitted models from
[`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md).

## Usage

``` r
pop_msy(x = NULL, model = "logistic", r = NULL, K = NULL, theta = 1)
```

## Arguments

- x:

  Optional `<pop_result>` from
  [`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md).
  If given, MSY is computed for each fitted model with a carrying
  capacity.

- model, r, K, theta:

  Model and parameters, used when `x` is `NULL` (as in
  [`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md)).

## Value

A tibble with columns `model`, `r`, `K`, `theta`, `b_msy`, `msy` and
`u_msy` (the fraction of the post-growth stock harvested), plus any
grouping columns of `x`.

## References

Schaefer, M. B. (1954). Some aspects of the dynamics of populations
important to the management of the commercial marine fisheries.
*Bulletin of the Inter-American Tropical Tuna Commission*, 1, 27-56.

## See also

Other harvesting:
[`pop_harvest_sim()`](https://tidypopr.in4metrix.dev/reference/pop_harvest_sim.md),
[`pop_surplus_production()`](https://tidypopr.in4metrix.dev/reference/pop_surplus_production.md)

## Examples

``` r
pop_msy(model = "logistic", r = 0.4, K = 1000)
#> # A tibble: 1 × 7
#>   model        r     K theta b_msy   msy u_msy
#>   <chr>    <dbl> <dbl> <lgl> <dbl> <dbl> <dbl>
#> 1 logistic   0.4  1000 NA     500.   100 0.167
pop_growth_fit(lynx_hudson, year, trappings, model = c("ricker", "theta_logistic")) |>
  pop_msy()
#> # A tibble: 2 × 7
#>   model              r     K  theta b_msy   msy u_msy
#>   <chr>          <dbl> <dbl>  <dbl> <dbl> <dbl> <dbl>
#> 1 ricker         0.268 1661. NA      802. 119.  0.129
#> 2 theta_logistic 0.674 1140.  0.351  451.  92.9 0.171
```
