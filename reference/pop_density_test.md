# Test for density dependence

`pop_density_test()` performs the parametric bootstrap likelihood ratio
test of Dennis and Taper (1994). The null model is a random walk with
drift, \\r_t = a + \varepsilon_t\\, and the alternative adds density
dependence, \\r_t = a + b N_t\\ (Ricker form) or \\r_t = a + b \log
N_t\\ (Gompertz form). Series are simulated under the fitted null model
to build the distribution of the signed root of the likelihood ratio,
which avoids the bias of ordinary regression tests of \\r_t\\ on
\\N_t\\.

## Usage

``` r
pop_density_test(
  .data,
  time,
  n,
  form = c("ricker", "gompertz"),
  nboot = 999,
  .by = NULL
)
```

## Arguments

- .data:

  A data frame or tibble with one row per census.

- time, n:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Columns with the census time and the abundance (counts, densities or
  an index).

- form:

  `"ricker"` (density measured as \\N\\) or `"gompertz"` (density
  measured as \\\log N\\).

- nboot:

  Number of bootstrap series.

- .by:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional columns identifying separate series.

## Value

A `<pop_result>` with one row per series and columns `form`, `a`, `b`
(the density-dependence slope; negative values mean negative feedback),
`lr` (the likelihood ratio statistic), `p_value` (one-sided bootstrap),
`n_obs` and `nboot`.

## References

Dennis, B. and Taper, M. L. (1994). Density dependence in time series
observations of natural populations: estimation and testing. *Ecological
Monographs*, 64, 205-224.
[doi:10.2307/2937041](https://doi.org/10.2307/2937041)

## See also

Other growth:
[`pop_gompertz_ss()`](https://tidypopr.in4metrix.dev/reference/pop_gompertz_ss.md),
[`pop_growth_fit()`](https://tidypopr.in4metrix.dev/reference/pop_growth_fit.md),
[`pop_growth_sim()`](https://tidypopr.in4metrix.dev/reference/pop_growth_sim.md)

## Examples

``` r
set.seed(4)
pop_density_test(lynx_hudson, year, trappings, form = "gompertz", nboot = 199)
#> # A pop_result: density_test: 1 x 7
#>   form         a      b    lr p_value n_obs nboot
#>   <chr>    <dbl>  <dbl> <dbl>   <dbl> <int> <int>
#> 1 gompertz  1.40 -0.206  12.1    0.02   113   199
```
