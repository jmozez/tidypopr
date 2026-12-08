# Genetic diversity within populations

`pop_diversity()` summarises genetic diversity in each population: the
number of alleles, allelic richness rarefied to a common sample size (El
Mousadik and Petit, 1996), observed heterozygosity \\H_o\\, unbiased
expected heterozygosity \\H_e = \frac{2n}{2n - 1}(1 - \sum p_i^2)\\
(Nei, 1978) and the inbreeding coefficient \\F\_{IS} = 1 - H_o/H_e\\.

## Usage

``` r
pop_diversity(g, by_locus = FALSE, rarefy = NULL)
```

## Arguments

- g:

  A
  [`pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md).

- by_locus:

  Return one row per population and locus (`TRUE`) or averages over loci
  for each population (`FALSE`).

- rarefy:

  Number of genes to rarefy allelic richness to. `NULL` uses the
  smallest number of genes typed at each locus in any population.

## Value

A tibble with columns `pop`, (`locus`), `n`, `n_alleles`,
`allelic_richness`, `ho`, `he` and `fis`.

## References

El Mousadik, A. and Petit, R. J. (1996). High level of genetic
differentiation for allelic richness among populations of the argan
tree. *Theoretical and Applied Genetics*, 92, 832-839.
[doi:10.1007/BF00221895](https://doi.org/10.1007/BF00221895)

Nei, M. (1978). Estimation of average heterozygosity and genetic
distance from a small number of individuals. *Genetics*, 89, 583-590.
[doi:10.1093/genetics/89.3.583](https://doi.org/10.1093/genetics/89.3.583)

## See also

Other population genetics:
[`pop_allele_freq()`](https://tidypopr.in4metrix.dev/reference/pop_allele_freq.md),
[`pop_bottleneck()`](https://tidypopr.in4metrix.dev/reference/pop_bottleneck.md),
[`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md),
[`pop_ibd()`](https://tidypopr.in4metrix.dev/reference/pop_ibd.md),
[`pop_inbreeding()`](https://tidypopr.in4metrix.dev/reference/pop_inbreeding.md),
[`pop_pairwise()`](https://tidypopr.in4metrix.dev/reference/pop_pairwise.md)

## Examples

``` r
g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
pop_diversity(g)
#> # A tibble: 17 × 7
#>    pop       n n_alleles allelic_richness    ho    he     fis
#>    <chr> <dbl>     <dbl>            <dbl> <dbl> <dbl>   <dbl>
#>  1 P01    9.78      4                3.91 0.572 0.649  0.118 
#>  2 P02   22         5.89             4.60 0.571 0.701  0.186 
#>  3 P03   12         5.56             5.05 0.611 0.719  0.150 
#>  4 P04   23         7.44             5.60 0.628 0.750  0.162 
#>  5 P05   15         5.33             4.51 0.563 0.640  0.121 
#>  6 P06   11         6.22             5.66 0.626 0.745  0.159 
#>  7 P07   13.4       4.67             4.28 0.546 0.667  0.181 
#>  8 P08   10         6                5.59 0.611 0.752  0.187 
#>  9 P09    9         4.78             4.69 0.741 0.694 -0.0669
#> 10 P10   11         5.11             4.73 0.626 0.698  0.103 
#> 11 P11   18.7       7.78             6.00 0.663 0.783  0.154 
#> 12 P12   13.7       5.78             5.00 0.557 0.667  0.165 
#> 13 P13   13         4.89             4.49 0.675 0.688  0.0184
#> 14 P14   16.2       6.78             5.85 0.684 0.789  0.134 
#> 15 P15   11         4.67             4.43 0.747 0.723 -0.0339
#> 16 P16   12         4.44             4.11 0.676 0.700  0.0351
#> 17 P17   12         4.38             4.02 0.598 0.605  0.0112
```
