# Stochastic population growth rate

`pop_stoch_lambda()` treats the matrices in each group as environmental
states drawn independently each year (with probabilities `probs`), and
estimates the stochastic growth rate \\\log\lambda_s\\ in two ways: by
simulation (the long-run mean of \\\log(N\_{t+1}/N_t)\\, Caswell 2001)
and by Tuljapurkar's small-noise approximation, \$\$\log\lambda_s
\approx \log\bar\lambda - \frac{1}{2\bar\lambda^2} \sum\_{ij}\sum\_{kl}
s\_{ij} s\_{kl}\\ \mathrm{Cov}(a\_{ij}, a\_{kl})\$\$ where
\\\bar\lambda\\ and \\s\\ come from the mean matrix.

## Usage

``` r
pop_stoch_lambda(
  x,
  matrix = NULL,
  years = 10000,
  burnin = 100,
  probs = NULL,
  level = 0.95,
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

- matrix:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  The matrix column. Can be omitted for a `<pop_mpm>`.

- years:

  Length of the simulation.

- burnin:

  Initial years discarded from the simulation.

- probs:

  Probabilities of each environmental state (matrix within a group).
  `NULL` means equal.

- level:

  Confidence level for the simulation estimate.

- .by:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional columns defining separate sets of matrices (for example
  species).

## Value

A `<pop_result>` with one row per group and columns `n_matrices`,
`lambda_mean_matrix`, `log_lambda_s`, `conf.low`, `conf.high`,
`log_lambda_s_tuljapurkar` and `lambda_s`.

## References

Tuljapurkar, S. D. (1982). Population dynamics in variable environments.
III. Evolutionary dynamics of r-selection. *Theoretical Population
Biology*, 21, 141-165.
[doi:10.1016/0040-5809(82)90010-7](https://doi.org/10.1016/0040-5809%2882%2990010-7)

## See also

Other matrix models:
[`pop_ipm()`](https://tidypopr.in4metrix.dev/reference/pop_ipm.md),
[`pop_leslie()`](https://tidypopr.in4metrix.dev/reference/pop_leslie.md),
[`pop_life_history()`](https://tidypopr.in4metrix.dev/reference/pop_life_history.md),
[`pop_ltre()`](https://tidypopr.in4metrix.dev/reference/pop_ltre.md)

Other viability:
[`pop_pva_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_pva_matrix.md)

## Examples

``` r
set.seed(1)
pop_stoch_lambda(mpm_hudsonia, years = 5000)
#> # A pop_result: stoch_lambda: 1 x 7
#>   n_matrices lambda_mean_matrix log_lambda_s conf.low conf.high
#>        <int>              <dbl>        <dbl>    <dbl>     <dbl>
#> 1          4              0.966      -0.0392  -0.0409   -0.0375
#> # ℹ 2 more variables: log_lambda_s_tuljapurkar <dbl>, lambda_s <dbl>
```
