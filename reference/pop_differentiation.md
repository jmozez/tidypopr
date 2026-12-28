# F-statistics and genetic differentiation

`pop_differentiation()` estimates hierarchical F-statistics with the
variance-component method of Weir and Cockerham (1984), giving
\\F\_{ST}\\ (\\\theta\\), \\F\_{IT}\\ and \\F\_{IS}\\ (\\f\\) for each
locus and over loci (as a ratio of summed components). It also gives
Nei's \\G\_{ST}\\, Hedrick's standardised \\G''\_{ST}\\ (Meirmans and
Hedrick, 2011) and Jost's (2008) \\D\\, computed from the unbiased
heterozygosities of Nei and Chesser (1983). Overall \\D\\ is the
harmonic mean over loci. Optional bootstrap confidence intervals
resample loci.

## Usage

``` r
pop_differentiation(g, nboot = 0, level = 0.95)
```

## Arguments

- g:

  A
  [`pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md)
  with at least two populations.

- nboot:

  Number of bootstrap resamples over loci (0 for none).

- level:

  Confidence level for the bootstrap.

## Value

A `<pop_result>` with one row per locus plus an `"overall"` row, and
columns `locus`, `fst`, `fit`, `fis`, `gst`, `gst_hedrick`, `jost_d`,
`hs` and `ht`. With `nboot > 0`,
[glance()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
gives bootstrap intervals for the overall values.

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
[`pop_diversity()`](https://tidypopr.in4metrix.dev/reference/pop_diversity.md),
[`pop_ibd()`](https://tidypopr.in4metrix.dev/reference/pop_ibd.md),
[`pop_inbreeding()`](https://tidypopr.in4metrix.dev/reference/pop_inbreeding.md),
[`pop_pairwise()`](https://tidypopr.in4metrix.dev/reference/pop_pairwise.md)

## Examples

``` r
g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
pop_differentiation(g)
#> # A pop_result: fstats: 10 x 9
#>    locus      fst    fit      fis    gst gst_hedrick jost_d    hs    ht
#>    <chr>    <dbl>  <dbl>    <dbl>  <dbl>       <dbl>  <dbl> <dbl> <dbl>
#>  1 fca23   0.0675 0.165   0.104   0.0694       0.287 0.230  0.744 0.799
#>  2 fca37   0.0699 0.260   0.205   0.0591       0.145 0.0874 0.567 0.603
#>  3 fca43   0.0689 0.151   0.0886  0.0623       0.258 0.205  0.744 0.794
#>  4 fca45   0.0765 0.0752 -0.00145 0.0729       0.266 0.204  0.708 0.764
#>  5 fca77   0.100  0.279   0.199   0.0960       0.467 0.407  0.783 0.866
#>  6 fca78   0.0703 0.184   0.123   0.0641       0.185 0.126  0.634 0.677
#>  7 fca90   0.0917 0.210   0.130   0.0904       0.368 0.302  0.741 0.814
#>  8 fca96   0.110  0.194   0.0949  0.119        0.385 0.297  0.675 0.766
#>  9 fca8    0.102  0.235   0.149   0.0962       0.460 0.399  0.779 0.862
#> 10 overall 0.0849 0.195   0.121   0.0821       0.298 0.199  0.708 0.772
```
