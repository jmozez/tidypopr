# Pairwise differentiation between populations

`pop_pairwise()` computes a differentiation statistic from
[`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md)
(multilocus) for every pair of populations.

## Usage

``` r
pop_pairwise(g, stat = c("fst", "jost_d", "gst_hedrick", "gst"))
```

## Arguments

- g:

  A
  [`pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md).

- stat:

  `"fst"` (Weir and Cockerham's \\\theta\\), `"jost_d"`, `"gst_hedrick"`
  or `"gst"`.

## Value

A `<pop_result>` with one row per pair and columns `pop1`, `pop2`,
`stat` and `value`.
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
draws a heat map.

## References

Weir, B. S. and Cockerham, C. C. (1984). Estimating F-statistics for the
analysis of population structure. *Evolution*, 38, 1358-1370.
[doi:10.2307/2408641](https://doi.org/10.2307/2408641)

Nei, M. and Chesser, R. K. (1983). Estimation of fixation indices and
gene diversities. *Annals of Human Genetics*, 47, 253-259.
[doi:10.1111/j.1469-1809.1983.tb00993.x](https://doi.org/10.1111/j.1469-1809.1983.tb00993.x)

Jost, L. (2008). GST and its relatives do not measure differentiation.
*Molecular Ecology*, 17, 4015-4026.
[doi:10.1111/j.1365-294X.2008.03887.x](https://doi.org/10.1111/j.1365-294X.2008.03887.x)

Meirmans, P. G. and Hedrick, P. W. (2011). Assessing population
structure: FST and related measures. *Molecular Ecology Resources*, 11,
5-18.
[doi:10.1111/j.1755-0998.2010.02927.x](https://doi.org/10.1111/j.1755-0998.2010.02927.x)

## See also

Other population genetics:
[`pop_allele_freq()`](https://tidypopr.in4metrix.dev/reference/pop_allele_freq.md),
[`pop_bottleneck()`](https://tidypopr.in4metrix.dev/reference/pop_bottleneck.md),
[`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md),
[`pop_diversity()`](https://tidypopr.in4metrix.dev/reference/pop_diversity.md),
[`pop_ibd()`](https://tidypopr.in4metrix.dev/reference/pop_ibd.md),
[`pop_inbreeding()`](https://tidypopr.in4metrix.dev/reference/pop_inbreeding.md)

## Examples

``` r
g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
pw <- pop_pairwise(dplyr::filter(g, colony %in% c("P01", "P02", "P03", "P04")))
pw
#> # A pop_result: pairwise: 6 x 4
#>   pop1  pop2  stat   value
#>   <chr> <chr> <chr>  <dbl>
#> 1 P01   P02   fst   0.131 
#> 2 P01   P03   fst   0.0846
#> 3 P01   P04   fst   0.0714
#> 4 P02   P03   fst   0.131 
#> 5 P02   P04   fst   0.107 
#> 6 P03   P04   fst   0.0194
```
