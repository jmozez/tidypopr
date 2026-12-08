# Life table response experiment

`pop_ltre()` decomposes the difference in \\\lambda\\ between each
matrix and a reference into contributions from every matrix entry, with
the fixed-design LTRE of Caswell (2001): \$\$\lambda^{(m)} -
\lambda^{(r)} \approx \sum\_{ij} (a^{(m)}\_{ij} - a^{(r)}\_{ij})\\
s\_{ij}\big\|\_{(A^{(m)} + A^{(r)})/2}\$\$ with sensitivities evaluated
at the matrix midway between treatment and reference.

## Usage

``` r
pop_ltre(x, matrix = NULL, reference = NULL, nonzero = TRUE)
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

- reference:

  The reference matrix. `NULL` (the default) uses the element-wise mean
  of all matrices in `x`.

- nonzero:

  Keep only entries with a non-zero contribution?

## Value

A `<pop_result>` with one row per matrix entry and columns `.row`, the
atomic columns of `x`, `from`, `to`, `difference` and `contribution`.
[glance()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
gives, for each matrix, the observed difference in \\\lambda\\ and the
sum of contributions.

## References

Caswell, H. (2001). *Matrix Population Models: Construction, Analysis,
and Interpretation*. 2nd edition. Sinauer, Sunderland.

## See also

Other matrix models:
[`pop_ipm()`](https://tidypopr.in4metrix.dev/reference/pop_ipm.md),
[`pop_leslie()`](https://tidypopr.in4metrix.dev/reference/pop_leslie.md),
[`pop_life_history()`](https://tidypopr.in4metrix.dev/reference/pop_life_history.md),
[`pop_stoch_lambda()`](https://tidypopr.in4metrix.dev/reference/pop_stoch_lambda.md)

## Examples

``` r
ltre <- pop_ltre(mpm_hudsonia)
glance(ltre)
#> # A tibble: 4 × 6
#>    .row species           year delta_lambda contribution_sum lambda_reference
#>   <int> <chr>            <int>        <dbl>            <dbl>            <dbl>
#> 1     1 Hudsonia montana  1985     -0.00664         -0.00531            0.966
#> 2     2 Hudsonia montana  1986      0.0438           0.0414             0.966
#> 3     3 Hudsonia montana  1987     -0.121           -0.116              0.966
#> 4     4 Hudsonia montana  1988      0.0523           0.0522             0.966
```
