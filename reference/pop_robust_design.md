# Pollock's robust design

`pop_robust_design()` analyses capture histories collected under
Pollock's (1982) robust design: several closely spaced secondary
occasions (closed population) within each of several primary periods
(open population). Abundance in each primary period is estimated with a
closed population model
([`pop_closed()`](https://tidypopr.in4metrix.dev/reference/pop_closed.md))
and survival between primary periods with a Cormack-Jolly-Seber model
([`pop_cjs()`](https://tidypopr.in4metrix.dev/reference/pop_cjs.md)) on
histories collapsed to the primary periods. This "ad hoc" robust design
allows heterogeneity or behavioural effects in the closed models, which
the Jolly-Seber model cannot. Recruits are \\B_t = N\_{t+1} - \phi_t
N_t\\.

## Usage

``` r
pop_robust_design(
  x,
  primary,
  model = "M0",
  phi = "time",
  p = "time",
  level = 0.95
)
```

## Arguments

- x:

  A
  [`pop_capture()`](https://tidypopr.in4metrix.dev/reference/pop_capture.md)
  in which each history has one character per secondary occasion.

- primary:

  An integer vector with the primary period of each secondary occasion,
  for example `rep(1:5, each = 3)`.

- model:

  The closed population model for each primary period.

- phi, p:

  Time structure of the CJS model between primary periods.

- level:

  Confidence level.

## Value

A `<pop_result>` with one row per primary period and columns `primary`,
`N`, `N_low`, `N_high`, `phi` (survival to the next primary period),
`phi_low`, `phi_high` and `recruits`.

## References

Pollock, K. H. (1982). A capture-recapture design robust to unequal
probability of capture. *Journal of Wildlife Management*, 46, 752-757.
[doi:10.2307/3808568](https://doi.org/10.2307/3808568)

## See also

Other capture-recapture:
[`pop_closed()`](https://tidypopr.in4metrix.dev/reference/pop_closed.md),
[`pop_jolly_seber()`](https://tidypopr.in4metrix.dev/reference/pop_jolly_seber.md),
[`pop_schnabel()`](https://tidypopr.in4metrix.dev/reference/pop_schnabel.md)

## Examples

``` r
rd <- pop_capture(robust_sim, ch)
pop_robust_design(rd, primary = rep(1:5, each = 4))
#> # A pop_result: robust_design: 5 x 8
#>   primary     N N_low N_high    phi phi_low phi_high recruits
#>     <int> <dbl> <dbl>  <dbl>  <dbl>   <dbl>    <dbl>    <dbl>
#> 1       1  208.  188.   240.  0.851   0.760    0.911     37.6
#> 2       2  215.  197.   243.  0.809   0.715    0.878     31.6
#> 3       3  205.  191.   229.  0.711   0.620    0.787     79.0
#> 4       4  225.  203.   260. NA      NA       NA         NA  
#> 5       5  228.  204.   264. NA      NA       NA         NA  
```
