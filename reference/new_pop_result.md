# Analysis result tibbles

Most tidypopr analyses return a `<pop_result>`: a tibble subclass that
also carries the fitted models, parameter tables and anything else that
[tidy()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md),
[glance()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md),
[augment()](https://tidypopr.in4metrix.dev/reference/tidy.pop_result.md)
and
[autoplot()](https://tidypopr.in4metrix.dev/reference/autoplot.pop_result.md)
need. The metadata is kept through `dplyr` verbs while the required
columns are present.

## Usage

``` r
new_pop_result(x, analysis, meta = list(), required = character())

is_pop_result(x)
```

## Arguments

- x:

  A data frame (constructor) or any object (predicate).

- analysis:

  A string naming the kind of result, for example `"growth"` or `"cjs"`.

- meta:

  A list of metadata.

- required:

  Columns that must be present for the class to be kept.

## Value

`new_pop_result()` returns a `<pop_result>` tibble. `is_pop_result()`
returns a single logical.

## Examples

``` r
fit <- pop_growth_fit(lynx_hudson, year, trappings, model = "ricker")
is_pop_result(fit)
#> [1] TRUE

x <- new_pop_result(tibble::tibble(id = 1:2), "custom", required = "id")
x
#> # A pop_result: custom: 2 x 1
#>      id
#>   <int>
#> 1     1
#> 2     2
```
