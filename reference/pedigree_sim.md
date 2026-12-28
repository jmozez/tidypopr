# Example pedigree with known inbreeding (simulated)

**Constructed example.** A ten-individual pedigree with full-sib and
parent-offspring matings.

## Usage

``` r
pedigree_sim
```

## Format

A tibble with 10 rows and 4 columns:

- id,sire,dam:

  Individual and parents (`NA` for founders).

- true_F:

  The known inbreeding coefficient: 0.25 for G (offspring of full sibs E
  and F) and 0.375 for J (offspring of G and its parent E).

## Source

Constructed for tidypopr.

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
