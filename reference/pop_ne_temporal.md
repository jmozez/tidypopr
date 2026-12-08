# Temporal estimates of effective population size

`pop_ne_temporal()` estimates the effective population size from the
change in allele frequencies between two samples taken `generations`
apart (the temporal method; Nei and Tajima, 1981; Waples, 1989). The
standardised variance in allele frequency \\F\\ is computed with one of
three estimators:

- `"jorde_ryman"`: \\F_s'\\ of Jorde and Ryman (2007), which is the
  least biased when rare alleles are present;

- `"nei_tajima"`: \\F_c\\ of Nei and Tajima (1981);

- `"pollak"`: \\F_k\\ of Pollak (1983).

## Usage

``` r
pop_ne_temporal(
  g,
  from = NULL,
  to = NULL,
  generations,
  method = c("jorde_ryman", "nei_tajima", "pollak"),
  census = NULL,
  level = 0.95
)
```

## Arguments

- g:

  A
  [`pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md)
  in which `pop` identifies the samples.

- from, to:

  The values of `pop` for the earlier and later samples. Default to the
  first two in sorted order.

- generations:

  Number of generations between the samples.

- method:

  `"jorde_ryman"`, `"nei_tajima"` or `"pollak"`.

- census:

  Optional census size, for sampling plan I.

- level:

  Confidence level.

## Value

A `<pop_result>` with one row and columns `method`, `f` (standardised
variance), `ne`, `conf.low`, `conf.high`, `s0`, `st`, `n_loci`,
`n_alleles` and `df`. A negative bias-corrected \\F\\ gives an infinite
\\N_e\\.

## Details

For \\F_c\\ and \\F_k\\ the sampling correction of Waples (1989) is
applied, \\N_e = t / \[2(F - 1/(2S_0) - 1/(2S_t))\]\\, where \\S\\ are
harmonic mean sample sizes (individuals). With `census` given, the
correction for sampling without replacement before reproduction
(sampling plan I) adds \\1/N\\. Confidence intervals use the chi-squared
approximation of Waples (1989) with \\n' = \sum_l (K_l - 1)\\ degrees of
freedom.

## References

Nei, M. and Tajima, F. (1981). Genetic drift and estimation of effective
population size. *Genetics*, 98, 625-640.
[doi:10.1093/genetics/98.3.625](https://doi.org/10.1093/genetics/98.3.625)

Waples, R. S. (1989). A generalized approach for estimating effective
population size from temporal changes in allele frequency. *Genetics*,
121, 379-391.
[doi:10.1093/genetics/121.2.379](https://doi.org/10.1093/genetics/121.2.379)

Jorde, P. E. and Ryman, N. (2007). Unbiased estimator for genetic drift
and effective population size. *Genetics*, 177, 927-935.
[doi:10.1534/genetics.107.075481](https://doi.org/10.1534/genetics.107.075481)

## See also

Other effective population size:
[`pop_ne_ld()`](https://tidypopr.in4metrix.dev/reference/pop_ne_ld.md),
[`pop_ne_sex_ratio()`](https://tidypopr.in4metrix.dev/reference/pop_ne_sex_ratio.md)

## Examples

``` r
g <- pop_genotypes(ne_sim, ind, locus, allele1, allele2, pop = sample)
pop_ne_temporal(g, generations = 10)
#> # A pop_result: ne_temporal: 1 x 10
#>   method           f    ne conf.low conf.high    s0    st n_loci n_alleles    df
#>   <chr>        <dbl> <dbl>    <dbl>     <dbl> <dbl> <dbl>  <int>     <dbl> <dbl>
#> 1 jorde_ryman 0.0277  455.     253.      995.    60    60     20       135   115
```
