# Simulate incidence function model dynamics

`pop_ifm_sim()` simulates patch occupancy forward in time from a fitted
[`pop_ifm()`](https://tidypopr.in4metrix.dev/reference/pop_ifm.md), with
colonisation probability \\C_i = S_i^2 / (S_i^2 + y^2)\\ and extinction
probability \\E_i = \min(1, e / A_i^x)\\, optionally reduced by the
rescue effect to \\(1 - C_i) E_i\\ (Hanski, 1994).

## Usage

``` r
pop_ifm_sim(fit, years = 100, nsim = 100, rescue = TRUE)
```

## Arguments

- fit:

  A `<pop_result>` from
  [`pop_ifm()`](https://tidypopr.in4metrix.dev/reference/pop_ifm.md).

- years:

  Number of years to simulate.

- nsim:

  Number of replicate simulations.

- rescue:

  Include the rescue effect?

## Value

A tibble with columns `sim`, `year`, `n_occupied` and `p_occupied`,
starting from the observed occupancy at year 0.

## See also

Other metapopulations:
[`pop_ifm()`](https://tidypopr.in4metrix.dev/reference/pop_ifm.md),
[`pop_levins()`](https://tidypopr.in4metrix.dev/reference/pop_levins.md),
[`pop_metapop_capacity()`](https://tidypopr.in4metrix.dev/reference/pop_metapop_capacity.md)

## Examples

``` r
set.seed(1)
fit <- pop_ifm(dplyr::filter(metapop_sim, year == 10), x, y, area, occupied)
sims <- pop_ifm_sim(fit, years = 50, nsim = 20)
tail(sims)
#> # A tibble: 6 × 4
#>     sim  year n_occupied p_occupied
#>   <int> <int>      <dbl>      <dbl>
#> 1    20    45         28      0.467
#> 2    20    46         27      0.45 
#> 3    20    47         31      0.517
#> 4    20    48         30      0.5  
#> 5    20    49         26      0.433
#> 6    20    50         28      0.467
```
