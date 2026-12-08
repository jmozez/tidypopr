# Stock-recruitment model

`pop_stock_recruit()` defines a stock-recruitment (or density-dependent
reproduction) model for use with
[`parsnip::fit()`](https://generics.r-lib.org/reference/fit.html),
workflows and tuning. The model takes one numeric predictor, the
parental stock \\S\\, and predicts recruits \\R\\, with multiplicative
log-normal error. Two engines are available:

- `"ricker"`: \\R = a S e^{-bS}\\ (Ricker, 1954), fitted as the linear
  regression \\\log(R/S) = \log a - bS\\;

- `"beverton_holt"`: \\R = a S / (1 + bS)\\ (Beverton and Holt, 1957),
  fitted by non-linear least squares on the log scale.

## Usage

``` r
pop_stock_recruit(mode = "regression", engine = "ricker")
```

## Arguments

- mode:

  A single character string for the type of model. The only possible
  value is `"regression"`.

- engine:

  `"ricker"` or `"beverton_holt"`.

## Value

A model specification object with classes `pop_stock_recruit` and
`model_spec`.

## Details

Predictions are medians, \\\hat R\\, on the original scale.

## References

Ricker, W. E. (1954). Stock and recruitment. *Journal of the Fisheries
Research Board of Canada*, 11, 559-623.
[doi:10.1139/f54-039](https://doi.org/10.1139/f54-039)

Beverton, R. J. H. and Holt, S. J. (1957). *On the Dynamics of Exploited
Fish Populations*. Fishery Investigations Series II, 19. HMSO, London.

## Examples

``` r
spec <- pop_stock_recruit(engine = "ricker")
spec
#> Stock-recruitment model specification (regression)
#> 
#> Computational engine: ricker 
#> 
fitted <- parsnip::fit(spec, recruits ~ spawners, data = salmon_sim)
tidy(fitted$fit)
#> # A tibble: 2 × 3
#>   term  estimate std.error
#>   <chr>    <dbl>     <dbl>
#> 1 a      4.69     0.631   
#> 2 b      0.00105  0.000120
predict(fitted, new_data = data.frame(spawners = c(100, 500, 1000)))
#> # A tibble: 3 × 1
#>   .pred
#>   <dbl>
#> 1  422.
#> 2 1385.
#> 3 1636.
```
