# Surplus production (biomass dynamics) models

`pop_surplus_production()` fits a surplus production model to a
fishery's catch series and an index of abundance (such as catch per unit
effort) with the observation-error estimator (Hilborn and Walters,
1992). Biomass follows \\B\_{t+1} = B_t + g(B_t) - C_t\\, with Schaefer
\\g(B) = rB(1 - B/K)\\, Fox \\g(B) = rB\log(K/B)\\ or Pella-Tomlinson
\\g(B) = (r/s)B\[1 - (B/K)^s\]\\ surplus production, and the index is
\\I_t = q B_t e^{\varepsilon_t}\\. The catchability \\q\\ and error
variance are concentrated out of the likelihood. The results include MSY
reference points and the latest stock status.

## Usage

``` r
pop_surplus_production(
  .data,
  time,
  catch,
  index,
  model = c("schaefer", "fox", "pella_tomlinson"),
  shape = 0.2,
  b1_ratio = 1,
  .by = NULL
)
```

## Arguments

- .data:

  A data frame with one row per year.

- time, catch, index:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Columns with the year, the catch and the abundance index (`NA` where
  missing).

- model:

  `"schaefer"`, `"fox"` or `"pella_tomlinson"`.

- shape:

  Shape parameter \\s\\ for the Pella-Tomlinson model.

- b1_ratio:

  Starting biomass as a fraction of \\K\\. `NULL` estimates it; the
  default 1 assumes an unfished stock.

- .by:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional columns identifying separate stocks.

## Value

A `<pop_result>` with one row per stock and columns `model`, `r`, `K`,
`q`, `b1_ratio`, `sigma`, `msy`, `b_msy`, `f_msy`, `b_status`
(\\B/B\_{MSY}\\ in the last year), `f_status` (\\F/F\_{MSY}\\ in the
last year), `loglik` and `aic`.
[augment()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
gives the biomass trajectory and
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
draws a Kobe plot.

## References

Hilborn, R. and Walters, C. J. (1992). *Quantitative Fisheries Stock
Assessment*. Chapman and Hall, New York.
[doi:10.1007/978-1-4615-3598-0](https://doi.org/10.1007/978-1-4615-3598-0)

Pella, J. J. and Tomlinson, P. K. (1969). A generalized stock production
model. *Bulletin of the Inter-American Tropical Tuna Commission*, 13,
419-496.

## See also

Other harvesting:
[`pop_harvest_sim()`](https://tidypopr.in4metrix.dev/reference/pop_harvest_sim.md),
[`pop_msy()`](https://tidypopr.in4metrix.dev/reference/pop_msy.md)

## Examples

``` r
fit <- pop_surplus_production(fishery_sim, year, catch, cpue)
fit
#> # A pop_result: surplus_production: 1 x 13
#>   model     r      K       q b1_ratio  sigma   msy b_msy f_msy b_status f_status
#>   <chr> <dbl>  <dbl>   <dbl>    <dbl>  <dbl> <dbl> <dbl> <dbl>    <dbl>    <dbl>
#> 1 scha… 0.347 11280. 4.23e-4        1 0.0714  979. 5640. 0.174     1.24    0.494
#> # ℹ 2 more variables: loglik <dbl>, aic <dbl>
autoplot(fit)
```
