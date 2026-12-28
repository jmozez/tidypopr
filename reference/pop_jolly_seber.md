# Jolly-Seber abundance, survival and recruitment

`pop_jolly_seber()` computes the classic Jolly-Seber estimates for an
open population (Jolly, 1965; Seber, 1965) with Seber's (1982)
small-sample adjustments: the marked population size \\M_t\\, abundance
\\N_t\\, survival \\\phi_t\\, recruitment \\B_t\\ and capture
probability \\p_t\\. Standard errors come from a non-parametric
bootstrap over individuals. All animals caught are assumed to be
released.

## Usage

``` r
pop_jolly_seber(x, nboot = 200, level = 0.95)
```

## Arguments

- x:

  A
  [`pop_capture()`](https://tidypopr.in4metrix.dev/reference/pop_capture.md).

- nboot:

  Number of bootstrap resamples (0 for none).

- level:

  Confidence level for the percentile intervals.

## Value

A `<pop_result>` with one row per occasion and columns `occasion`, `n`,
`m`, `r`, `z`, `M`, `N`, `phi` (survival to the next occasion), `B`
(recruits entering between this occasion and the next), `p`, and
`N_low`, `N_high`, `phi_low` and `phi_high` from the bootstrap.
Quantities that are not estimable are `NA`.

## References

Jolly, G. M. (1965). Explicit estimates from capture-recapture data with
both death and immigration-stochastic model. *Biometrika*, 52, 225-247.
[doi:10.2307/2333826](https://doi.org/10.2307/2333826)

Seber, G. A. F. (1982). *The Estimation of Animal Abundance and Related
Parameters*. 2nd edition. Griffin, London.

## See also

Other capture-recapture:
[`pop_closed()`](https://tidypopr.in4metrix.dev/reference/pop_closed.md),
[`pop_robust_design()`](https://tidypopr.in4metrix.dev/reference/pop_robust_design.md),
[`pop_schnabel()`](https://tidypopr.in4metrix.dev/reference/pop_schnabel.md)

## Examples

``` r
set.seed(1)
pop_jolly_seber(pop_capture(dipper, ch), nboot = 50)
#> # A pop_result: jolly_seber: 7 x 14
#>   occasion     n     m     r     z     M     N    phi     B      p N_low N_high
#>      <int> <dbl> <dbl> <dbl> <dbl> <dbl> <dbl>  <dbl> <dbl>  <dbl> <dbl>  <dbl>
#> 1        1    22     0    13     0   0    NA    0.713  NA   NA      NA      NA 
#> 2        2    60    11    25     2  15.7  79.8  0.435  47.6  0.701  53.6   126.
#> 3        3    78    26    36     1  28.1  82.3  0.478  46.8  0.924  65.5   103.
#> 4        4    80    35    48     2  38.3  86.2  0.626  42.7  0.914  74.3   113.
#> 5        5    88    47    51     3  52.1  96.7  0.598  46.3  0.902  81.5   121.
#> 6        6    98    52    52     2  55.7 104.  NA      NA    0.933  88.9   122.
#> 7        7    93    54     0     0  NA    NA   NA      NA   NA      NA      NA 
#> # ℹ 2 more variables: phi_low <dbl>, phi_high <dbl>
```
