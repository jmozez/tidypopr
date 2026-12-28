# Linkage disequilibrium estimates of effective population size

`pop_ne_ld()` estimates the contemporary effective population size of
each population from linkage disequilibrium among unlinked loci (Hill,
1981), with the bias correction of Waples (2006) and Waples and Do
(2008) used in LDNe. For each pair of loci the squared composite
correlation \\r^2\\ (Burrows' \\\Delta\\, which needs no phase
information) is averaged over alleles with frequency at least `pcrit`,
weighting by \\(1 - p_a)(1 - p_b)\\ so that multi-allelic pairs
contribute \\(K_1 - 1)(K_2 - 1)\\ independent comparisons. The expected
\\r^2\\ from sampling, \\E(r^2\_{sample})\\, is removed and \$\$\hat N_e
= \frac{1/3 + \sqrt{1/9 - 2.76\\ r'^2}}{2 r'^2}\$\$ for harmonic mean
sample sizes \\S \ge 30\\ (with the matching small-sample formula below
30). Parametric confidence intervals use a chi-squared distribution with
the number of independent comparisons as degrees of freedom, which can
be too narrow when many loci are physically linked.

## Usage

``` r
pop_ne_ld(g, pcrit = 0.05, level = 0.95)
```

## Arguments

- g:

  A
  [`pop_genotypes()`](https://tidypopr.in4metrix.dev/reference/pop_genotypes.md).

- pcrit:

  Minimum allele frequency used.

- level:

  Confidence level.

## Value

A `<pop_result>` with one row per population and columns `pop`, `s`
(harmonic mean sample size), `r2`, `r2_expected`, `ne`, `conf.low`,
`conf.high`, `n_pairs` and `df`. A non-positive corrected \\r^2\\ gives
an infinite \\N_e\\.

## References

Hill, W. G. (1981). Estimation of effective population size from data on
linkage disequilibrium. *Genetical Research*, 38, 209-216.
[doi:10.1017/S0016672300020553](https://doi.org/10.1017/S0016672300020553)

Waples, R. S. (2006). A bias correction for estimates of effective
population size based on linkage disequilibrium at unlinked gene loci.
*Conservation Genetics*, 7, 167-184.
[doi:10.1007/s10592-005-9100-y](https://doi.org/10.1007/s10592-005-9100-y)

Waples, R. S. and Do, C. (2008). LDNE: a program for estimating
effective population size from data on linkage disequilibrium.
*Molecular Ecology Resources*, 8, 753-756.
[doi:10.1111/j.1755-0998.2007.02061.x](https://doi.org/10.1111/j.1755-0998.2007.02061.x)

## See also

Other effective population size:
[`pop_ne_sex_ratio()`](https://tidypopr.in4metrix.dev/reference/pop_ne_sex_ratio.md),
[`pop_ne_temporal()`](https://tidypopr.in4metrix.dev/reference/pop_ne_temporal.md)

## Examples

``` r
g <- pop_genotypes(ne_sim, ind, locus, allele1, allele2, pop = sample)
pop_ne_ld(g)
#> # A pop_result: ne_ld: 2 x 9
#>   pop       s     r2 r2_expected    ne conf.low conf.high n_pairs    df
#>   <chr> <dbl>  <dbl>       <dbl> <dbl>    <dbl>     <dbl>   <int> <dbl>
#> 1 gen00    60 0.0179      0.0176  924.     264.       Inf     190  3342
#> 2 gen10    60 0.0184      0.0176  394.     184.       Inf     190  3111
```
