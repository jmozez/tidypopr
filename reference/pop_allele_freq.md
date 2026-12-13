# Allele frequencies

`pop_allele_freq()` counts alleles in each population and locus.

## Usage

``` r
pop_allele_freq(g)
```

## Arguments

- g:

  A
  [`pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md).

## Value

A tibble with columns `pop`, `locus`, `allele`, `count`, `n_genes`
(twice the number of genotyped individuals) and `freq`.

## See also

Other population genetics:
[`pop_bottleneck()`](https://tidypopr.in4metrix.dev/reference/pop_bottleneck.md),
[`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md),
[`pop_diversity()`](https://tidypopr.in4metrix.dev/reference/pop_diversity.md),
[`pop_ibd()`](https://tidypopr.in4metrix.dev/reference/pop_ibd.md),
[`pop_inbreeding()`](https://tidypopr.in4metrix.dev/reference/pop_inbreeding.md),
[`pop_pairwise()`](https://tidypopr.in4metrix.dev/reference/pop_pairwise.md)

## Examples

``` r
g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
pop_allele_freq(g)
#> # A tibble: 839 × 6
#>    pop   locus allele count n_genes  freq
#>    <chr> <chr> <chr>  <dbl>   <dbl> <dbl>
#>  1 P01   fca23 146        9      20  0.45
#>  2 P01   fca23 136        6      20  0.3 
#>  3 P01   fca23 138        2      20  0.1 
#>  4 P01   fca23 132        2      20  0.1 
#>  5 P01   fca23 140        1      20  0.05
#>  6 P01   fca37 208       16      20  0.8 
#>  7 P01   fca37 212        2      20  0.1 
#>  8 P01   fca37 210        2      20  0.1 
#>  9 P01   fca43 145        5      20  0.25
#> 10 P01   fca43 135        1      20  0.05
#> # ℹ 829 more rows
```
