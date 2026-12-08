# Heterozygosity-excess bottleneck tests

`pop_bottleneck()` tests for a recent reduction in effective population
size with the heterozygosity-excess method of Cornuet and Luikart
(1996). After a bottleneck, rare alleles are lost faster than
heterozygosity, so the observed expected heterozygosity \\H_e\\ exceeds
\\H\_{eq}\\, the heterozygosity expected at mutation-drift equilibrium
given the observed number of alleles. \\H\_{eq}\\ is simulated for each
locus under the infinite alleles model (`"iam"`, exact sampling from the
Ewens distribution, conditional on the number of alleles), the stepwise
mutation model (`"smm"`) or the two-phase model (`"tpm"`; Di Rienzo et
al., 1994), the last two by coalescent simulation. Excess across loci is
tested with a one-tailed Wilcoxon signed-rank test, as recommended by
Piry et al. (1999), and the mode-shift indicator of Luikart et al.
(1998) is reported.

## Usage

``` r
pop_bottleneck(
  g,
  model = c("iam", "smm", "tpm"),
  nsim = 1000,
  p_single = 0.9,
  var_multi = 12
)
```

## Arguments

- g:

  A
  [`pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md).

- model:

  `"iam"`, `"smm"` or `"tpm"`.

- nsim:

  Number of simulations per locus.

- p_single:

  Proportion of single-step mutations (TPM).

- var_multi:

  Variance of multi-step mutation sizes (TPM).

## Value

A `<pop_result>` with one row per population and columns `pop`, `model`,
`n_loci`, `n_excess`, `expected_excess`, `p_wilcoxon` and `mode_shift`.
[augment()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
gives per-locus `he`, `heq_mean`, `heq_sd` and `p_excess`.

## References

Cornuet, J. M. and Luikart, G. (1996). Description and power analysis of
two tests for detecting recent population bottlenecks from allele
frequency data. *Genetics*, 144, 2001-2014.
[doi:10.1093/genetics/144.4.2001](https://doi.org/10.1093/genetics/144.4.2001)

Luikart, G., Allendorf, F. W., Cornuet, J. M. and Sherwin, W. B. (1998).
Distortion of allele frequency distributions provides a test for recent
population bottlenecks. *Journal of Heredity*, 89, 238-247.
[doi:10.1093/jhered/89.3.238](https://doi.org/10.1093/jhered/89.3.238)

Piry, S., Luikart, G. and Cornuet, J. M. (1999). BOTTLENECK: a computer
program for detecting recent reductions in the effective population size
using allele frequency data. *Journal of Heredity*, 90, 502-503.
[doi:10.1093/jhered/90.4.502](https://doi.org/10.1093/jhered/90.4.502)

## See also

Other population genetics:
[`pop_allele_freq()`](https://tidypopr.in4metrix.dev/reference/pop_allele_freq.md),
[`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md),
[`pop_diversity()`](https://tidypopr.in4metrix.dev/reference/pop_diversity.md),
[`pop_ibd()`](https://tidypopr.in4metrix.dev/reference/pop_ibd.md),
[`pop_inbreeding()`](https://tidypopr.in4metrix.dev/reference/pop_inbreeding.md),
[`pop_pairwise()`](https://tidypopr.in4metrix.dev/reference/pop_pairwise.md)

## Examples

``` r
set.seed(1)
g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
bt <- pop_bottleneck(dplyr::filter(g, colony == "P17"), nsim = 200)
bt
#> # A pop_result: bottleneck: 1 x 7
#>   pop   model n_loci n_excess expected_excess p_wilcoxon mode_shift
#>   <chr> <chr>  <int>    <int>           <dbl>      <dbl> <lgl>     
#> 1 P17   iam        8        5             4.5      0.147 FALSE     
```
