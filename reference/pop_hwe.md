# Hardy-Weinberg equilibrium and heterozygosity

For each locus (and group), counts the alleles, computes observed and
expected heterozygosity (Nei's 1978 unbiased estimator) and the
inbreeding coefficient `F_is`, and tests Hardy-Weinberg equilibrium:
exactly for two alleles (Wigginton et al. 2005), and by a Monte Carlo
permutation test of the probability of the genotypes given the allele
counts for more alleles (Guo and Thompson 1992).

## Usage

``` r
pop_hwe(data, genotype, locus, .by = NULL, sep = "/", nsim = 2000, seed = NULL)
```

## Arguments

- data:

  A data frame with one row per individual and locus.

- genotype:

  Column of genotypes written as two alleles separated by `sep`, e.g.
  `"A/B"` or `"152/160"`; missing genotypes are `NA`.

- locus:

  Column naming the locus.

- .by:

  Optional grouping columns, usually the population.

- sep:

  Separator between the two alleles.

- nsim:

  Monte Carlo replicates for loci with more than two alleles.

- seed:

  Optional random seed.

## Value

A `pop_hwe` tibble with one row per group and locus: `n` genotyped
individuals, `alleles`, observed (`Ho`) and expected (`He`)
heterozygosity, `Fis`, the `p.value` and the `method` used.

## References

Nei M (1978). Estimation of average heterozygosity and genetic distance
from a small number of individuals. *Genetics* 89, 583-590.
[doi:10.1093/genetics/89.3.583](https://doi.org/10.1093/genetics/89.3.583)

Wigginton JE, Cutler DJ, Abecasis GR (2005). A note on exact tests of
Hardy-Weinberg equilibrium. *American Journal of Human Genetics* 76,
887-893. [doi:10.1086/429864](https://doi.org/10.1086/429864)

Guo SW, Thompson EA (1992). Performing the exact test of Hardy-Weinberg
proportion for multiple alleles. *Biometrics* 48, 361-372.
[doi:10.2307/2532296](https://doi.org/10.2307/2532296)

## Examples

``` r
pop_hwe(reef_fish, genotype, locus, .by = reef, nsim = 500, seed = 1)
#> # A tibble: 48 × 9
#>    reef  locus     n alleles    Ho    He      Fis p.value method     
#>    <chr> <chr> <int>   <int> <dbl> <dbl>    <dbl>   <dbl> <chr>      
#>  1 Kimbe L01      40       6 0.7   0.798  0.123    0.0878 monte carlo
#>  2 Kimbe L02      40       5 0.725 0.720 -0.00703  0.0599 monte carlo
#>  3 Kimbe L03      40       8 0.825 0.840  0.0177   0.998  monte carlo
#>  4 Kimbe L04      39       8 0.744 0.731 -0.0173   0.383  monte carlo
#>  5 Kimbe L05      39       6 0.795 0.816  0.0253   0.411  monte carlo
#>  6 Kimbe L06      40       5 0.725 0.694 -0.0452   0.461  monte carlo
#>  7 Kimbe L07      40       4 0.475 0.558  0.149    0.591  monte carlo
#>  8 Kimbe L08      40       4 0.425 0.436  0.0261   0.569  monte carlo
#>  9 Kimbe L09      40       6 0.625 0.660  0.0532   0.637  monte carlo
#> 10 Kimbe L10      40       7 0.8   0.837  0.0446   0.669  monte carlo
#> # ℹ 38 more rows
```
