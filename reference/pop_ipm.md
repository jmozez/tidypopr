# Integral projection model from individual data

`pop_ipm()` builds a simple size-structured integral projection model
(IPM) from individual-level data, following Easterling et al. (2000) and
Merow et al. (2014). Survival is a logistic regression on size, growth
is a normal linear regression of next size on current size (among
survivors), offspring number is a Poisson regression on size and recruit
sizes are normal. The kernel \$\$K(z', z) = s(z)\\ g(z' \mid z) + p_e\\
f(z)\\ c(z')\$\$ is discretised with the midpoint rule on `n_mesh`
cells. Growth and recruit size densities are renormalised on the mesh so
that no individuals are lost off its edges (eviction; Williams et al.,
2012).

## Usage

``` r
pop_ipm(
  .data,
  size,
  size_next,
  surv,
  fec,
  establishment = NULL,
  n_mesh = 100,
  lower = NULL,
  upper = NULL
)
```

## Arguments

- .data:

  A data frame with one row per individual and census.

- size, size_next:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Size at time \\t\\ and \\t + 1\\ (on the scale used for modelling,
  often log size).

- surv:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Survival from \\t\\ to \\t + 1\\ (0 or 1).

- fec:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Number of offspring (for example seeds) produced at time \\t\\.

- establishment:

  Probability that an offspring becomes a recruit at the next census.
  `NULL` estimates it as the number of recruits divided by the total
  number of offspring.

- n_mesh:

  Number of mesh cells.

- lower, upper:

  Limits of the size range. `NULL` uses the observed range extended by
  10 percent.

## Value

A `<pop_result>` with one row and columns `lambda`, `damping_ratio`,
`establishment`, `n_mesh`, `lower`, `upper` and the list columns
`matrix` (the discretised kernel), `mat_u` (survival and growth),
`mat_f` (reproduction) and `mesh` (cell midpoints). Pass it to
[`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md) to
use the matrix tools, for example `pop_mpm(fit, matrix, mat_u, mat_f)`.
[tidy()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
gives the vital rate regressions,
[augment()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
the stable size distribution and reproductive value, and
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
the kernel.

## Details

Rows with a missing `size` and a known `size_next` are treated as new
recruits, which is the usual layout of IPM census data.

## References

Easterling, M. R., Ellner, S. P. and Dixon, P. M. (2000). Size-specific
sensitivity: applying a new structured population model. *Ecology*, 81,
694-708.
[doi:10.1890/0012-9658(2000)081\[0694:SSSAAN\]2.0.CO;2](https://doi.org/10.1890/0012-9658%282000%29081%5B0694%3ASSSAAN%5D2.0.CO%3B2)

Merow, C. et al. (2014). Advancing population ecology with integral
projection models: a practical guide. *Methods in Ecology and
Evolution*, 5, 99-110.
[doi:10.1111/2041-210X.12146](https://doi.org/10.1111/2041-210X.12146)

Williams, J. L., Miller, T. E. X. and Ellner, S. P. (2012). Avoiding
unintentional eviction from integral projection models. *Ecology*, 93,
2008-2014. [doi:10.1890/11-2147.1](https://doi.org/10.1890/11-2147.1)

## See also

Other matrix models:
[`pop_leslie()`](https://tidypopr.in4metrix.dev/reference/pop_leslie.md),
[`pop_life_history()`](https://tidypopr.in4metrix.dev/reference/pop_life_history.md),
[`pop_ltre()`](https://tidypopr.in4metrix.dev/reference/pop_ltre.md),
[`pop_stoch_lambda()`](https://tidypopr.in4metrix.dev/reference/pop_stoch_lambda.md)

## Examples

``` r
fit <- pop_ipm(ipm_plants, size, size_next, surv, fec, n_mesh = 80)
fit
#> # A pop_result: ipm: 1 x 10
#>   lambda damping_ratio establishment n_mesh  lower upper matrix   mat_u   
#>    <dbl>         <dbl>         <dbl>  <int>  <dbl> <dbl> <list>   <list>  
#> 1  0.908          1.49        0.0205     80 -0.552  8.03 <dbl[…]> <dbl[…]>
#> # ℹ 2 more variables: mat_f <list>, mesh <list>
tidy(fit)
#> # A tibble: 10 × 6
#>    process       term        estimate std.error statistic    p.value
#>    <chr>         <chr>          <dbl>     <dbl>     <dbl>      <dbl>
#>  1 survival      (Intercept)  -1.42      0.346      -4.11  4.02e-  5
#>  2 survival      size          0.950     0.115       8.29  1.13e- 16
#>  3 growth        (Intercept)   0.899     0.0783     11.5   3.37e- 27
#>  4 growth        size          0.754     0.0204     37.0   2.20e-144
#>  5 fecundity     (Intercept)  -2.00      0.0760    -26.3   1.25e-152
#>  6 fecundity     size          0.900     0.0160     56.2   0        
#>  7 growth        sd            0.496    NA          NA    NA        
#>  8 recruit_size  mean          1.57     NA          NA    NA        
#>  9 recruit_size  sd            0.540    NA          NA    NA        
#> 10 establishment probability   0.0205   NA          NA    NA        
fit |> pop_mpm(matrix, mat_u, mat_f) |> pop_life_history()
#> # A pop_mpm: 1 matrices (80 stages) in `matrix`
#>   lambda damping_ratio establishment n_mesh  lower upper matrix   mat_u   
#>    <dbl>         <dbl>         <dbl>  <int>  <dbl> <dbl> <list>   <list>  
#> 1  0.908          1.49        0.0205     80 -0.552  8.03 <dbl[…]> <dbl[…]>
#> # ℹ 6 more variables: mat_f <list>, mesh <list>, r0 <dbl>,
#> #   generation_time <dbl>, life_expectancy <dbl>, p_reproduce <dbl>
```
