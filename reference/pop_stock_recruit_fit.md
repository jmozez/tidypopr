# Fit function for stock-recruitment engines

The engine fit function used by
[`pop_stock_recruit()`](https://tidypopr.in4metrix.dev/reference/pop_stock_recruit.md).
It is exported so that parsnip can call it, and can also be used
directly with a formula of the form `recruits ~ stock`.

## Usage

``` r
pop_stock_recruit_fit(formula, data, model = c("ricker", "beverton_holt"), ...)

# S3 method for class 'pop_stock_recruit_fit'
predict(object, new_data, ...)
```

## Arguments

- formula:

  A formula with one numeric predictor.

- data:

  A data frame.

- model:

  `"ricker"` or `"beverton_holt"`.

- ...:

  Not used.

- object:

  A `pop_stock_recruit_fit` object.

- new_data:

  A data frame with the predictor column.

## Value

`pop_stock_recruit_fit()` returns an object of class
`pop_stock_recruit_fit`. The
[`predict()`](https://rdrr.io/r/stats/predict.html) method returns a
numeric vector.

## Examples

``` r
fit <- pop_stock_recruit_fit(recruits ~ spawners, salmon_sim, model = "beverton_holt")
fit
#> Stock-recruitment fit (beverton_holt) of `recruits` on `spawners`
#> # A tibble: 2 × 3
#>   term  estimate std.error
#>   <chr>    <dbl>     <dbl>
#> 1 a      7.04      2.75   
#> 2 b      0.00376   0.00197
predict(fit, data.frame(spawners = 400))
#> [1] 1124.867
```
