# Fit population growth models to counts

Fits exponential, logistic and Gompertz growth curves to a time series
of counts by maximum likelihood, with a Poisson likelihood so the models
can be compared by AIC. Standard errors come from the observed
information, inflated by the Pearson dispersion when the counts vary
more than a Poisson allows (quasi-likelihood; McCullagh and Nelder
1989).

## Usage

``` r
pop_growth(
  data,
  time,
  count,
  model = c("exponential", "logistic", "gompertz"),
  .by = NULL,
  level = 0.95
)
```

## Arguments

- data:

  A data frame with one row per count.

- time, count:

  Columns with the time and the count (non-negative).

- model:

  One or more of `"exponential"`, `"logistic"` and `"gompertz"`.

- .by:

  Optional grouping columns: a separate fit for each group.

- level:

  Confidence level for the intervals.

## Value

A `pop_growth` tibble with one row per group and model: the initial size
`N0`, the intrinsic rate of increase `r` and the carrying capacity `K`
with confidence limits, the doubling time (exponential), the
log-likelihood, AIC, `delta_aic` within each group and the dispersion.
[`augment()`](https://generics.r-lib.org/reference/augment.html) gives
the fitted curves and
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
draws them.

## Details

The models, with time `t` measured from the first count:

- exponential: \\N(t) = N_0 e^{rt}\\

- logistic: \\N(t) = K / (1 + (K/N_0 - 1) e^{-rt})\\

- Gompertz: \\N(t) = K \exp(\log(N_0/K) e^{-rt})\\

## References

McCullagh P, Nelder JA (1989). *Generalized Linear Models*, 2nd edition.
Chapman and Hall.

## Examples

``` r
fits <- pop_growth(cultures, day, count, .by = culture)
fits
#> # A tibble: 9 × 19
#>   culture model         n    N0 N0_low N0_high      r   r_se  r_low r_high     K
#>   <chr>   <chr>     <int> <dbl>  <dbl>   <dbl>  <dbl>  <dbl>  <dbl>  <dbl> <dbl>
#> 1 A       exponent…    21 80.2  46.8    137.   0.0962 0.0190 0.0589  0.134   NA 
#> 2 A       logistic     21  4.41  2.02     9.64 0.633  0.0676 0.500   0.766  386.
#> 3 A       gompertz     21  1.01  0.114    8.95 0.299  0.0407 0.219   0.379  412.
#> 4 B       exponent…    21 39.6  24.3     64.5  0.150  0.0160 0.119   0.182   NA 
#> 5 B       logistic     21  6.36  3.14    12.9  0.415  0.0455 0.326   0.504  563.
#> 6 B       gompertz     21  1.41  0.294    6.75 0.174  0.0242 0.126   0.221  720.
#> 7 C       exponent…    21 93.6  60.8    144.   0.0763 0.0159 0.0452  0.107   NA 
#> 8 C       logistic     21  5.60  2.85    11.0  0.771  0.0822 0.610   0.932  305.
#> 9 C       gompertz     21  1.42  0.288    6.95 0.399  0.0439 0.313   0.485  316.
#> # ℹ 8 more variables: K_low <dbl>, K_high <dbl>, doubling_time <dbl>,
#> #   loglik <dbl>, aic <dbl>, delta_aic <dbl>, dispersion <dbl>, converged <lgl>
autoplot(fits)
```
