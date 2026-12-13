# Capture history tibbles

`pop_capture()` marks a column of capture histories, such as `"0110"`,
for the capture-mark-recapture functions. Each character is one sampling
occasion: `1` for captured and `0` for not captured. An optional
frequency column gives the number of individuals that share each
history.

## Usage

``` r
pop_capture(.data, ch, freq = NULL)

new_pop_capture(
  x = tibble::tibble(ch = character()),
  ch_col = "ch",
  freq_col = NULL
)

is_pop_capture(x)
```

## Arguments

- .data:

  A data frame or tibble.

- ch:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  The column of capture histories (strings of 0 and 1, all the same
  length).

- freq:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional column of non-negative whole-number frequencies.

- x:

  For `new_pop_capture()`, a data frame. For `is_pop_capture()`, any
  object.

- ch_col, freq_col:

  For `new_pop_capture()`, the column names.

## Value

`pop_capture()` and `new_pop_capture()` return a `<pop_capture>`, a
tibble subclass. `is_pop_capture()` returns a single logical.

## Examples

``` r
caps <- pop_capture(dipper, ch)
caps
#> # A pop_capture: 294 capture histories over 7 occasions
#>    ch      sex   
#>    <chr>   <fct> 
#>  1 0000001 Female
#>  2 0000001 Female
#>  3 0000001 Female
#>  4 0000001 Female
#>  5 0000001 Female
#>  6 0000001 Female
#>  7 0000001 Female
#>  8 0000001 Female
#>  9 0000001 Female
#> 10 0000001 Female
#> # ℹ 284 more rows
caps |> dplyr::filter(sex == "Female") |> is_pop_capture()
#> [1] TRUE
```
