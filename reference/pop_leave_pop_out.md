# Leave-one-population-out cross-validation

`pop_leave_pop_out()` holds out each population (or site, colony or
stock) in turn, which tests how well a model transfers to a population
it has not seen. This is the honest way to validate models built from
several populations, because individuals within a population share genes
and environments.

## Usage

``` r
pop_leave_pop_out(.data, pop)
```

## Arguments

- .data:

  A data frame.

- pop:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  The population column.

## Value

An `rset` of class `pop_leave_pop_out` with columns `splits` and `id`
(the held-out population).

## References

Roberts, D. R. et al. (2017). Cross-validation strategies for data with
temporal, spatial, hierarchical, or phylogenetic structure. *Ecography*,
40, 913-929.
[doi:10.1111/ecog.02881](https://doi.org/10.1111/ecog.02881)

## See also

Other tidypopr resampling:
[`pop_time_block_cv()`](https://tidypopr.in4metrix.dev/reference/pop_time_block_cv.md)

## Examples

``` r
folds <- pop_leave_pop_out(nancy_cats, colony)
folds
#> # A tibble: 17 × 2
#>    splits             id   
#>    <list>             <chr>
#>  1 <split [2043/90]>  P01  
#>  2 <split [1935/198]> P02  
#>  3 <split [2025/108]> P03  
#>  4 <split [1926/207]> P04  
#>  5 <split [1998/135]> P05  
#>  6 <split [2034/99]>  P06  
#>  7 <split [2007/126]> P07  
#>  8 <split [2043/90]>  P08  
#>  9 <split [2052/81]>  P09  
#> 10 <split [2034/99]>  P10  
#> 11 <split [1953/180]> P11  
#> 12 <split [2007/126]> P12  
#> 13 <split [2016/117]> P13  
#> 14 <split [1980/153]> P14  
#> 15 <split [2034/99]>  P15  
#> 16 <split [2025/108]> P16  
#> 17 <split [2016/117]> P17  
```
