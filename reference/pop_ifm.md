# Incidence function model

`pop_ifm()` fits Hanski's (1994) incidence function model (IFM) to a
snapshot of patch occupancy. The incidence (long-run probability of
occupancy) of patch \\i\\ is \$\$J_i = \frac{1}{1 + e' / (S_i^2
A_i^x)}\$\$ with connectivity \\S_i = \sum\_{j \ne i} O_j \exp(-\alpha
d\_{ij}) A_j^b\\, where \\O_j\\ is occupancy, \\A\\ is patch area and
\\d\_{ij}\\ the distance between patches. The model is linear on the
logit scale, \\\mathrm{logit}\\ J_i = -\log e' + 2\log S_i + x \log
A_i\\, and is fitted as a binomial GLM with \\2\log S_i\\ as an offset;
\\\alpha\\ (the inverse of the mean dispersal distance) is estimated by
profile likelihood unless given. The extinction parameters are split as
\\e = A_0^x\\ (so patches of area \\A_0\\ go extinct with certainty) and
\\y^2 = e'/e\\, for use in
[`pop_ifm_sim()`](https://tidypopr.in4metrix.dev/reference/pop_ifm_sim.md).

## Usage

``` r
pop_ifm(.data, x, y, area, occupied, alpha = NULL, b = 0.5, a0 = NULL)
```

## Arguments

- .data:

  A data frame with one row per patch.

- x, y, area, occupied:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Columns with patch coordinates, patch area and occupancy (0 or 1).

- alpha:

  Dispersal parameter (in inverse distance units). `NULL` estimates it.

- b:

  Scaling of emigration with source patch area.

- a0:

  Minimum patch area for persistence. `NULL` uses the smallest occupied
  patch.

## Value

A `<pop_result>` with one row and columns `alpha`, `x_area` (the area
exponent \\x\\), `e_prime`, `e`, `y2`, `a0`, `n_patches`, `n_occupied`,
`loglik` and `aic`.
[augment()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
gives each patch's connectivity and fitted incidence.

## References

Hanski, I. (1994). A practical model of metapopulation dynamics.
*Journal of Animal Ecology*, 63, 151-162.
[doi:10.2307/5591](https://doi.org/10.2307/5591)

## See also

Other metapopulations:
[`pop_ifm_sim()`](https://tidypopr.in4metrix.dev/reference/pop_ifm_sim.md),
[`pop_levins()`](https://tidypopr.in4metrix.dev/reference/pop_levins.md),
[`pop_metapop_capacity()`](https://tidypopr.in4metrix.dev/reference/pop_metapop_capacity.md)

## Examples

``` r
snap <- dplyr::filter(metapop_sim, year == 10)
fit <- pop_ifm(snap, x, y, area, occupied)
fit
#> # A pop_result: ifm: 1 x 10
#>   alpha x_area e_prime     e    y2    a0 n_patches n_occupied loglik   aic
#>   <dbl>  <dbl>   <dbl> <dbl> <dbl> <dbl>     <int>      <dbl>  <dbl> <dbl>
#> 1  1.14  0.975    1.31 0.241  5.43 0.232        60         27  -18.5  43.1
head(augment(fit))
#> # A tibble: 6 × 6
#>       x     y  area occupied connectivity  .fitted
#>   <dbl> <dbl> <dbl>    <dbl>        <dbl>    <dbl>
#> 1  5.85  9.15 0.878        0       0.159  0.0168  
#> 2  1.14  2.87 0.913        0       0.631  0.218   
#> 3  6.84  6.74 0.701        0       1.20   0.439   
#> 4  9.93  7.34 1.23         0       0.0979 0.00888 
#> 5  5.35  4.42 0.415        1       3.50   0.799   
#> 6  9.67  8.48 0.343        0       0.0470 0.000596
```
