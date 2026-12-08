# Matrix-based population viability analysis

`pop_pva_matrix()` simulates stochastic projections in which each year's
matrix is drawn from the matrices in a group (environmental
stochasticity), optionally with demographic stochasticity (binomial
survival and Poisson reproduction, which needs `mat_u` and `mat_f`
columns in a
[`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md)). It
reports the cumulative probability of quasi-extinction, that is of the
total population (or the stages in `stages`) falling below `threshold`.

## Usage

``` r
pop_pva_matrix(
  x,
  n0,
  years = 50,
  threshold = 1,
  nsim = 1000,
  matrix = NULL,
  probs = NULL,
  stages = NULL,
  demographic = FALSE,
  .by = NULL
)
```

## Arguments

- x:

  A [`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md)
  or a data frame with a list column of matrices. For a single matrix,
  use
  [`pop_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_matrix.md)
  instead.

- n0:

  Starting population: one value per stage, or a single total spread
  over the stable stage distribution of the mean matrix.

- years:

  Projection horizon.

- threshold:

  Quasi-extinction threshold.

- nsim:

  Number of replicate simulations.

- matrix:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  The matrix column. Can be omitted for a `<pop_mpm>`.

- probs:

  Probabilities of each environmental state (matrix within a group).
  `NULL` means equal.

- stages:

  Stages counted against the threshold (indices or names). `NULL` counts
  all stages.

- demographic:

  Add demographic stochasticity?

- .by:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional columns defining separate sets of matrices (for example
  species).

## Value

A `<pop_result>` with one row per group and columns `p_quasi_extinction`
(by `years`), `median_final_n`, `mean_log_growth` and `nsim`.
[augment()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
returns the cumulative risk curve, and
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
draws it.

## References

Morris, W. F. and Doak, D. F. (2002). *Quantitative Conservation
Biology*. Sinauer, Sunderland.

## See also

Other viability:
[`pop_stoch_lambda()`](https://tidypopr.in4metrix.dev/reference/pop_stoch_lambda.md)

## Examples

``` r
set.seed(2)
pva <- pop_pva_matrix(mpm_hudsonia, n0 = 500, years = 50, threshold = 50, nsim = 200)
pva
#> # A pop_result: pva_matrix: 1 x 4
#>   p_quasi_extinction median_final_n mean_log_growth  nsim
#>                <dbl>          <dbl>           <dbl> <dbl>
#> 1              0.155           86.3         -0.0361   200
```
