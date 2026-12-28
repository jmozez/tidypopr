# Median symmetric accuracy

`median_sym_accuracy()` is the median symmetric accuracy of Morley et
al. (2018), \$\$\zeta = 100\\(e^{\mathrm{median}\\\|\log(\hat y /
y)\|} - 1)\$\$ a percentage error on the log scale that treats over- and
under-estimates by the same factor equally and is robust to outliers. It
suits abundance and population size forecasts, which are positive and
span orders of magnitude.

## Usage

``` r
median_sym_accuracy(data, ...)

# S3 method for class 'data.frame'
median_sym_accuracy(
  data,
  truth,
  estimate,
  na_rm = TRUE,
  case_weights = NULL,
  ...
)

median_sym_accuracy_vec(
  truth,
  estimate,
  na_rm = TRUE,
  case_weights = NULL,
  ...
)
```

## Arguments

- data:

  A data frame with the `truth` and `estimate` columns.

- ...:

  Not used.

- truth, estimate:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Observed and predicted positive values (vectors for `_vec()`).

- na_rm:

  Remove missing values before computing?

- case_weights:

  Not supported; must be `NULL`.

## Value

For the data frame method, a tibble with columns `.metric`, `.estimator`
and `.estimate`. For `median_sym_accuracy_vec()`, a single number.

## References

Morley, S. K., Brito, T. V. and Welling, D. T. (2018). Measures of model
performance based on the log accuracy ratio. *Space Weather*, 16, 69-88.
[doi:10.1002/2017SW001669](https://doi.org/10.1002/2017SW001669)

## See also

Other tidypopr metrics:
[`sym_signed_bias()`](https://tidypopr.in4metrix.dev/reference/sym_signed_bias.md)

## Examples

``` r
counts <- tibble::tibble(observed = c(10, 50, 200, 800),
                         predicted = c(12, 40, 260, 700))
median_sym_accuracy(counts, observed, predicted)
#> # A tibble: 1 × 3
#>   .metric             .estimator .estimate
#>   <chr>               <chr>          <dbl>
#> 1 median_sym_accuracy standard        22.5
```
