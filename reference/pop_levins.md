# Levins metapopulation model from occupancy time series

`pop_levins()` estimates the colonisation and extinction parameters of a
discrete-time Levins (1969) metapopulation from repeated surveys of
patch occupancy. An occupied patch goes extinct with probability \\e\\
each step and an empty patch is colonised with probability \\1 -
\exp(-c\\ p_t)\\, where \\p_t\\ is the fraction of patches occupied.
Both are estimated by maximum likelihood from the observed transitions.
The equilibrium occupancy \\p^\*\\ solves \\p = p(1 - e) + (1 - p)(1 -
e^{-cp})\\; in continuous time this reduces to Levins' \\p^\* = 1 -
e/c\\.

## Usage

``` r
pop_levins(.data, patch, time, occupied, .by = NULL)
```

## Arguments

- .data:

  A data frame with one row per patch and survey.

- patch, time, occupied:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Columns with the patch identifier, survey time and occupancy (0 or 1,
  or logical).

- .by:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional columns identifying separate metapopulations.

## Value

A `<pop_result>` with one row per metapopulation and columns
`extinction` (\\e\\), `colonisation` (\\c\\), `p_star`, `p_star_levins`
(\\1 - e/c\\), `p_mean` (mean observed occupancy), `n_transitions` and
`loglik`.

## References

Levins, R. (1969). Some demographic and genetic consequences of
environmental heterogeneity for biological control. *Bulletin of the
Entomological Society of America*, 15, 237-240.
[doi:10.1093/besa/15.3.237](https://doi.org/10.1093/besa/15.3.237)

## See also

Other metapopulations:
[`pop_ifm()`](https://tidypopr.in4metrix.dev/reference/pop_ifm.md),
[`pop_ifm_sim()`](https://tidypopr.in4metrix.dev/reference/pop_ifm_sim.md),
[`pop_metapop_capacity()`](https://tidypopr.in4metrix.dev/reference/pop_metapop_capacity.md)

## Examples

``` r
pop_levins(metapop_sim, patch, year, occupied)
#> # A pop_result: levins: 1 x 7
#>   extinction colonisation p_star p_star_levins p_mean n_transitions loglik
#>        <dbl>        <dbl>  <dbl>         <dbl>  <dbl>         <int>  <dbl>
#> 1      0.221        0.477  0.482         0.537  0.415           540  -267.
```
