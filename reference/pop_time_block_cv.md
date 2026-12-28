# Blocked cross-validation for population time series

`pop_time_block_cv()` splits a time series into `v` contiguous blocks of
time. Each block is held out in turn, and observations within `gap` time
units of the block are dropped from the analysis set (hv-block
cross-validation; Racine, 2000), so serial correlation does not leak
information between training and testing. Rows sharing a time value (for
example several populations surveyed in the same year) stay together.

## Usage

``` r
pop_time_block_cv(.data, time, v = 5, gap = 0)
```

## Arguments

- .data:

  A data frame.

- time:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  The time column.

- v:

  Number of blocks.

- gap:

  Number of time units dropped either side of the assessment block.

## Value

An `rset` of class `pop_time_block_cv` with columns `splits` and `id`.

## References

Racine, J. (2000). Consistent cross-validatory model-selection for
dependent data: hv-block cross-validation. *Journal of Econometrics*,
99, 39-61.
[doi:10.1016/S0304-4076(00)00030-0](https://doi.org/10.1016/S0304-4076%2800%2900030-0)

## See also

Other tidypopr resampling:
[`pop_leave_pop_out()`](https://tidypopr.in4metrix.dev/reference/pop_leave_pop_out.md)

## Examples

``` r
folds <- pop_time_block_cv(lynx_hudson, year, v = 5, gap = 2)
folds
#> # A tibble: 5 × 2
#>   splits          id     
#>   <list>          <chr>  
#> 1 <split [89/23]> Block01
#> 2 <split [87/23]> Block02
#> 3 <split [88/22]> Block03
#> 4 <split [87/23]> Block04
#> 5 <split [89/23]> Block05
range(rsample::assessment(folds$splits[[1]])$year)
#> [1] 1821 1843
```
