# Closed population capture-recapture models

`pop_closed()` estimates population size from capture histories of a
closed population with the full likelihood models of Otis et al. (1978):
`"M0"` (constant capture probability), `"Mt"` (capture probability
varies by occasion), `"Mb"` (a behavioural response, with different
first capture and recapture probabilities) and `"Mh2"` (individual
heterogeneity as a two-class finite mixture; Pledger, 2000). Models are
ranked by AICc. Intervals for \\N\\ are log-normal (Chao, 1987).

## Usage

``` r
pop_closed(x, model = c("M0", "Mt", "Mb", "Mh2"), level = 0.95)
```

## Arguments

- x:

  A
  [`pop_capture()`](https://tidypopr.in4metrix.dev/reference/pop_capture.md).

- model:

  One or more of `"M0"`, `"Mt"`, `"Mb"` and `"Mh2"`.

- level:

  Confidence level.

## Value

A `<pop_result>` with one row per model and columns `model`, `N`,
`std.error`, `conf.low`, `conf.high`, `n_seen`, `n_par`, `loglik`,
`aicc` and `delta_aicc`.
[tidy()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
gives the capture probabilities.

## References

Otis, D. L., Burnham, K. P., White, G. C. and Anderson, D. R. (1978).
Statistical inference from capture data on closed animal populations.
*Wildlife Monographs*, 62, 3-135.

Pledger, S. (2000). Unified maximum likelihood estimates for closed
capture-recapture models using mixtures. *Biometrics*, 56, 434-442.
[doi:10.1111/j.0006-341X.2000.00434.x](https://doi.org/10.1111/j.0006-341X.2000.00434.x)

Chao, A. (1987). Estimating the population size for capture-recapture
data with unequal catchability. *Biometrics*, 43, 783-791.
[doi:10.2307/2531532](https://doi.org/10.2307/2531532)

## See also

Other capture-recapture:
[`pop_jolly_seber()`](https://tidypopr.in4metrix.dev/reference/pop_jolly_seber.md),
[`pop_robust_design()`](https://tidypopr.in4metrix.dev/reference/pop_robust_design.md),
[`pop_schnabel()`](https://tidypopr.in4metrix.dev/reference/pop_schnabel.md)

## Examples

``` r
hares <- pop_capture(snowshoe_hares, ch)
pop_closed(hares, model = c("M0", "Mt", "Mb", "Mh2"))
#> # A pop_result: closed: 4 x 10
#>   model     N std.error conf.low conf.high n_seen n_par loglik  aicc delta_aicc
#>   <chr> <dbl>     <dbl>    <dbl>     <dbl>  <dbl> <int>  <dbl> <dbl>      <dbl>
#> 1 M0     74.7      3.39     70.6      85.1     68     2  -39.5  83.1       5.34
#> 2 Mt     74.3      3.29     70.4      84.5     68     7  -34.3  84.6       6.78
#> 3 Mb     79.1      7.31     71.4     104.      68     3  -39.0  84.3       6.50
#> 4 Mh2    76.7      4.13     71.6      89.0     68     4  -34.6  77.8       0   
```
