# Symmetric signed percentage bias

`sym_signed_bias()` is the symmetric signed percentage bias of Morley et
al. (2018), \$\$100\\ \mathrm{sign}(M)\\(e^{\|M\|} - 1), \quad M =
\mathrm{median}\\\log(\hat y / y)\$\$ Positive values mean systematic
over-estimation and negative values under-estimation, by the same factor
in either direction. The ideal value is 0.

## Usage

``` r
sym_signed_bias(data, ...)

# S3 method for class 'data.frame'
sym_signed_bias(data, truth, estimate, na_rm = TRUE, case_weights = NULL, ...)

sym_signed_bias_vec(truth, estimate, na_rm = TRUE, case_weights = NULL, ...)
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
and `.estimate`. For `sym_signed_bias_vec()`, a single number.

## References

Morley, S. K., Brito, T. V. and Welling, D. T. (2018). Measures of model
performance based on the log accuracy ratio. *Space Weather*, 16, 69-88.
[doi:10.1002/2017SW001669](https://doi.org/10.1002/2017SW001669)

## See also

Other tidypopr metrics:
[`median_sym_accuracy()`](https://tidypopr.in4metrix.dev/reference/median_sym_accuracy.md)

## Examples

``` r
counts <- tibble::tibble(observed = c(10, 50, 200, 800),
                         predicted = c(12, 40, 260, 700))
sym_signed_bias(counts, observed, predicted)
#> # A tibble: 1 × 3
#>   .metric         .estimator .estimate
#>   <chr>           <chr>          <dbl>
#> 1 sym_signed_bias standard        2.47
```
