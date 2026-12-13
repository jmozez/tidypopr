# Life history traits from matrix population models

`pop_life_history()` derives life history traits from the
survival-growth (\\U\\) and reproduction (\\F\\) submatrices, using the
fundamental matrix \\N = (I - U)^{-1}\\ (Caswell, 2001). It returns the
net reproductive rate \\R_0\\ (the dominant eigenvalue of \\FN\\), the
generation time \\T = \log R_0 / \log\lambda\\, the mean life expectancy
of an individual starting in `start` and the probability that such an
individual reaches a reproductive stage (one with non-zero fecundity).

## Usage

``` r
pop_life_history(x, start = 1)
```

## Arguments

- x:

  A [`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md)
  with `mat_u` and `mat_f` columns.

- start:

  Index of the stage at birth (default 1).

## Value

`x` with new columns `lambda`, `r0`, `generation_time`,
`life_expectancy` and `p_reproduce`.

## References

Caswell, H. (2001). *Matrix Population Models: Construction, Analysis,
and Interpretation*. 2nd edition. Sinauer, Sunderland.

## See also

Other matrix models:
[`pop_ipm()`](https://tidypopr.in4metrix.dev/reference/pop_ipm.md),
[`pop_leslie()`](https://tidypopr.in4metrix.dev/reference/pop_leslie.md),
[`pop_ltre()`](https://tidypopr.in4metrix.dev/reference/pop_ltre.md),
[`pop_stoch_lambda()`](https://tidypopr.in4metrix.dev/reference/pop_stoch_lambda.md)

## Examples

``` r
pop_life_history(mpm_classics)
#> # A pop_mpm: 3 matrices (6, 4, 5 stages) in `A`
#>   species    common_name kingdom source A        U        F        lambda     r0
#>   <chr>      <chr>       <chr>   <chr>  <list>   <list>   <list>    <dbl>  <dbl>
#> 1 Dipsacus … Teasel      Plantae Werne… <dbl[…]> <dbl[…]> <dbl[…]>  2.33  14.4  
#> 2 Orcinus o… Killer wha… Animal… Braul… <dbl[…]> <dbl[…]> <dbl[…]>  1.03   2.01 
#> 3 Caretta c… Loggerhead… Animal… Crowd… <dbl[…]> <dbl[…]> <dbl[…]>  0.952  0.455
#> # ℹ 3 more variables: generation_time <dbl>, life_expectancy <dbl>,
#> #   p_reproduce <dbl>
```
