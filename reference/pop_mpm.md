# Matrix population model tibbles

`pop_mpm()` marks a list column of square projection matrices as a
matrix population model (MPM) database, in the same spirit as the
COMPADRE and COMADRE databases: one row per matrix, with any metadata
(species, site, year, treatment) in ordinary columns. Optional list
columns of survival-growth (`U`) and reproduction (`F`) submatrices,
where `A = U + F`, unlock life history traits in
[`pop_life_history()`](https://tidypopr.in4metrix.dev/reference/pop_life_history.md).
The class survives `dplyr` verbs that keep the matrix column, so
functions such as
[`pop_ltre()`](https://tidypopr.in4metrix.dev/reference/pop_ltre.md) and
[`pop_life_history()`](https://tidypopr.in4metrix.dev/reference/pop_life_history.md)
do not need the column named again.

## Usage

``` r
pop_mpm(.data, matrix, mat_u = NULL, mat_f = NULL)

new_pop_mpm(
  x = tibble::tibble(A = list()),
  matrix_col = "A",
  u_col = NULL,
  f_col = NULL
)

is_pop_mpm(x)
```

## Arguments

- .data:

  A data frame or tibble.

- matrix:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  A list column of square, non-negative projection matrices (`A`).

- mat_u, mat_f:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional list columns of survival-growth and reproduction submatrices.

- x:

  For `new_pop_mpm()`, a data frame. For `is_pop_mpm()`, any object.

- matrix_col, u_col, f_col:

  For `new_pop_mpm()`, the column names.

## Value

`pop_mpm()` and `new_pop_mpm()` return a `<pop_mpm>`, a tibble subclass.
`is_pop_mpm()` returns a single logical.

## See also

[`pop_leslie()`](https://tidypopr.in4metrix.dev/reference/pop_leslie.md)
to build age-structured matrices.

## Examples

``` r
mpm_classics
#> # A pop_mpm: 3 matrices (6, 4, 5 stages) in `A`
#>   species             common_name      kingdom source A        U        F       
#>   <chr>               <chr>            <chr>   <chr>  <list>   <list>   <list>  
#> 1 Dipsacus sylvestris Teasel           Plantae Werne… <dbl[…]> <dbl[…]> <dbl[…]>
#> 2 Orcinus orca        Killer whale     Animal… Braul… <dbl[…]> <dbl[…]> <dbl[…]>
#> 3 Caretta caretta     Loggerhead sea … Animal… Crowd… <dbl[…]> <dbl[…]> <dbl[…]>
is_pop_mpm(mpm_classics)
#> [1] TRUE

# Build one from a plain list of matrices
mats <- tibble::tibble(
  site = c("a", "b"),
  A = list(matrix(c(0, 0.5, 2, 0.8), 2), matrix(c(0, 0.4, 1.5, 0.7), 2))
)
pop_mpm(mats, A)
#> # A pop_mpm: 2 matrices (2 stages) in `A`
#>   site  A            
#>   <chr> <list>       
#> 1 a     <dbl [2 × 2]>
#> 2 b     <dbl [2 × 2]>
```
