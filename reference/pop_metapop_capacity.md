# Metapopulation capacity of a fragmented landscape

`pop_metapop_capacity()` computes the metapopulation capacity
\\\lambda_M\\ of Hanski and Ovaskainen (2000): the leading eigenvalue of
the landscape matrix with elements \\m\_{ij} = \exp(-\alpha d\_{ij}) A_i
A_j\\ for \\i \ne j\\. A species persists when \\\lambda_M \> e/c\\, its
extinction-to-colonisation ratio. The squared elements of the leading
eigenvector give each patch's contribution to persistence, which ranks
patches for conservation.

## Usage

``` r
pop_metapop_capacity(.data, x, y, area, alpha)
```

## Arguments

- .data:

  A data frame with one row per patch.

- x, y, area:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Patch coordinates and areas.

- alpha:

  Dispersal parameter (inverse of mean dispersal distance).

## Value

A `<pop_result>` with one row and columns `capacity` and `n_patches`.
[augment()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
gives each patch's `patch_value` (summing to 1).

## References

Hanski, I. and Ovaskainen, O. (2000). The metapopulation capacity of a
fragmented landscape. *Nature*, 404, 755-758.
[doi:10.1038/35008063](https://doi.org/10.1038/35008063)

## See also

Other metapopulations:
[`pop_ifm()`](https://tidypopr.in4metrix.dev/reference/pop_ifm.md),
[`pop_ifm_sim()`](https://tidypopr.in4metrix.dev/reference/pop_ifm_sim.md),
[`pop_levins()`](https://tidypopr.in4metrix.dev/reference/pop_levins.md)

## Examples

``` r
patches <- dplyr::filter(metapop_sim, year == 1)
cap <- pop_metapop_capacity(patches, x, y, area, alpha = 1)
cap
#> # A pop_result: metapop_capacity: 1 x 2
#>   capacity n_patches
#>      <dbl>     <int>
#> 1     8.59        60
```
