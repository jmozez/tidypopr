# Pedigree inbreeding coefficients

`pop_inbreeding()` computes Wright's inbreeding coefficient \\F\\ of
every individual in a pedigree from the additive relationship matrix,
built with the tabular method (Henderson, 1976): \\F_i = a\_{ii} - 1\\.
Founders (with unknown parents) have \\F = 0\\. Parents need not appear
before their offspring.

## Usage

``` r
pop_inbreeding(.data, id, sire, dam)
```

## Arguments

- .data:

  A data frame with one row per individual.

- id, sire, dam:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Columns with the individual, its father and its mother. Unknown
  parents are `NA` or `"0"`.

## Value

`.data` as a tibble with a new column `F`, plus `kinship` (the mean
kinship of each individual with all others, a common measure for
conservation breeding).

## References

Henderson, C. R. (1976). A simple method for computing the inverse of a
numerator relationship matrix used in prediction of breeding values.
*Biometrics*, 32, 69-83.
[doi:10.2307/2529339](https://doi.org/10.2307/2529339)

Wright, S. (1922). Coefficients of inbreeding and relationship.
*American Naturalist*, 56, 330-338.
[doi:10.1086/279872](https://doi.org/10.1086/279872)

## See also

Other population genetics:
[`pop_allele_freq()`](https://tidypopr.in4metrix.dev/reference/pop_allele_freq.md),
[`pop_bottleneck()`](https://tidypopr.in4metrix.dev/reference/pop_bottleneck.md),
[`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md),
[`pop_diversity()`](https://tidypopr.in4metrix.dev/reference/pop_diversity.md),
[`pop_ibd()`](https://tidypopr.in4metrix.dev/reference/pop_ibd.md),
[`pop_pairwise()`](https://tidypopr.in4metrix.dev/reference/pop_pairwise.md)

## Examples

``` r
pop_inbreeding(pedigree_sim, id, sire, dam)
#> # A tibble: 10 × 6
#>    id    sire  dam   true_F     F kinship
#>    <chr> <chr> <chr>  <dbl> <dbl>   <dbl>
#>  1 A     NA    NA     0     0      0.125 
#>  2 B     NA    NA     0     0      0.125 
#>  3 C     NA    NA     0     0      0.0417
#>  4 D     NA    NA     0     0      0.0417
#>  5 E     A     B      0     0      0.194 
#>  6 F     A     B      0     0      0.181 
#>  7 G     E     F      0.25  0.25   0.229 
#>  8 H     C     D      0     0      0.0833
#>  9 I     G     H      0     0      0.188 
#> 10 J     G     E      0.375 0.375  0.222 
```
