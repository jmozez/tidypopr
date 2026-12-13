# Isolation by distance

`pop_ibd()` relates pairwise genetic differentiation to geographic
distance. Following Rousset (1997), \\F\_{ST}\\ values are linearised as
\\F\_{ST}/(1 - F\_{ST})\\ and regressed on log distance (for
two-dimensional habitats) or distance (one-dimensional). Significance is
assessed with a Mantel test that permutes population labels.

## Usage

``` r
pop_ibd(
  pairwise,
  coords,
  pop,
  x,
  y,
  log_distance = TRUE,
  lonlat = FALSE,
  nperm = 999
)
```

## Arguments

- pairwise:

  A `<pop_result>` from
  [`pop_pairwise()`](https://tidypopr.in4metrix.dev/reference/pop_pairwise.md).

- coords:

  A data frame with one row per population.

- pop, x, y:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Columns of `coords` with the population label and coordinates
  (projected, or longitude and latitude when `lonlat = TRUE`).

- log_distance:

  Use log distance (two-dimensional habitat)?

- lonlat:

  Are coordinates longitude and latitude (degrees)? Then great-circle
  distances in kilometres are used.

- nperm:

  Number of Mantel permutations.

## Value

A `<pop_result>` with one row and columns `stat`, `slope`, `intercept`,
`mantel_r`, `p_value`, `n_pairs` and `nperm`.
[augment()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
gives the pairs with their distance and response, and
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
draws the regression.

## References

Rousset, F. (1997). Genetic differentiation and estimation of gene flow
from F-statistics under isolation by distance. *Genetics*, 145,
1219-1228.
[doi:10.1093/genetics/145.4.1219](https://doi.org/10.1093/genetics/145.4.1219)

Mantel, N. (1967). The detection of disease clustering and a generalized
regression approach. *Cancer Research*, 27, 209-220.

## See also

Other population genetics:
[`pop_allele_freq()`](https://tidypopr.in4metrix.dev/reference/pop_allele_freq.md),
[`pop_bottleneck()`](https://tidypopr.in4metrix.dev/reference/pop_bottleneck.md),
[`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md),
[`pop_diversity()`](https://tidypopr.in4metrix.dev/reference/pop_diversity.md),
[`pop_inbreeding()`](https://tidypopr.in4metrix.dev/reference/pop_inbreeding.md),
[`pop_pairwise()`](https://tidypopr.in4metrix.dev/reference/pop_pairwise.md)

## Examples

``` r
set.seed(1)
g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
pw <- pop_pairwise(g)
ibd <- pop_ibd(pw, nancy_coords, colony, x, y, nperm = 199)
ibd
#> # A pop_result: ibd: 1 x 7
#>   stat           slope intercept mantel_r p_value n_pairs nperm
#>   <chr>          <dbl>     <dbl>    <dbl>   <dbl>   <int> <dbl>
#> 1 fst/(1-fst) -0.00448     0.119  -0.0700   0.785     136   199
```
