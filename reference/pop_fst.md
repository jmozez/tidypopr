# F-statistics (Weir and Cockerham 1984)

Estimates `Fst` (\\\theta\\), `Fis` (\\f\\) and `Fit` (\\F\\) for each
locus and over all loci (as ratios of summed variance components) with
Weir and Cockerham's (1984) estimators, which correct for the number of
populations and their sample sizes. Confidence limits for the multilocus
values come from bootstrapping over loci, and `pairwise = TRUE` gives
`Fst` between every pair of populations.

## Usage

``` r
pop_fst(
  data,
  genotype,
  locus,
  pop,
  sep = "/",
  nboot = 0,
  level = 0.95,
  pairwise = FALSE,
  seed = NULL
)
```

## Arguments

- data:

  A data frame with one row per individual and locus.

- genotype:

  Column of genotypes written as two alleles separated by `sep`, e.g.
  `"A/B"` or `"152/160"`; missing genotypes are `NA`.

- locus:

  Column naming the locus.

- pop:

  Column naming the population.

- sep:

  Separator between the two alleles.

- nboot:

  Bootstrap replicates over loci (0 for none).

- level:

  Confidence level.

- pairwise:

  If `TRUE`, return pairwise `Fst` instead.

- seed:

  Optional random seed.

## Value

A `pop_fst` tibble with one row per locus and a row `"all"` for the
multilocus estimates, or with pairwise values: `pop1`, `pop2` and `Fst`.

## References

Weir BS, Cockerham CC (1984). Estimating F-statistics for the analysis
of population structure. *Evolution* 38, 1358-1370.
[doi:10.2307/2408641](https://doi.org/10.2307/2408641)

## Examples

``` r
pop_fst(reef_fish, genotype, locus, reef, nboot = 200, seed = 1)
#> # A tibble: 13 × 6
#>    locus    Fst    Fit      Fis Fst_low Fst_high
#>    <chr>  <dbl>  <dbl>    <dbl>   <dbl>    <dbl>
#>  1 L01   0.0451 0.0792  0.0357  NA       NA     
#>  2 L02   0.0792 0.0976  0.0200  NA       NA     
#>  3 L03   0.0477 0.105   0.0601  NA       NA     
#>  4 L04   0.0695 0.120   0.0547  NA       NA     
#>  5 L05   0.0396 0.0882  0.0506  NA       NA     
#>  6 L06   0.121  0.147   0.0294  NA       NA     
#>  7 L07   0.0961 0.174   0.0859  NA       NA     
#>  8 L08   0.135  0.145   0.0118  NA       NA     
#>  9 L09   0.0321 0.0297 -0.00252 NA       NA     
#> 10 L10   0.0515 0.0795  0.0295  NA       NA     
#> 11 L11   0.0258 0.157   0.135   NA       NA     
#> 12 L12   0.0454 0.106   0.0639  NA       NA     
#> 13 all   0.0641 0.107   0.0463   0.0469   0.0826
pop_fst(reef_fish, genotype, locus, reef, pairwise = TRUE)
#> # A tibble: 6 × 3
#>   pop1      pop2            Fst
#>   <chr>     <chr>         <dbl>
#> 1 Kimbe     Madang       0.0536
#> 2 Kimbe     Milne Bay    0.0683
#> 3 Kimbe     Port Moresby 0.0672
#> 4 Madang    Milne Bay    0.0520
#> 5 Madang    Port Moresby 0.0705
#> 6 Milne Bay Port Moresby 0.0709
```
