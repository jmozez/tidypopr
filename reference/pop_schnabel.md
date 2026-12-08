# Multiple-census (Schnabel) abundance estimates

`pop_schnabel()` estimates closed population size from a series of
samples in which every unmarked capture is marked and released. It
returns Chapman's version of the Schnabel estimator, \\\hat N = \sum_t
C_t M_t / (\sum_t R_t + 1)\\, with a Poisson interval, and the
Schumacher-Eschmeyer regression estimator, \\\hat N = \sum_t C_t M_t^2 /
\sum_t R_t M_t\\, with a \\t\\ interval on \\1/N\\.

## Usage

``` r
pop_schnabel(
  .data,
  caught,
  recaptured,
  marked = NULL,
  level = 0.95,
  .by = NULL
)
```

## Arguments

- .data:

  A data frame with one row per sample, in time order.

- caught, recaptured:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Columns with the total catch \\C_t\\ and the number of marked animals
  in the catch \\R_t\\.

- marked:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional column with the number of marked animals at large before each
  sample, \\M_t\\. By default it is the cumulative number of new marks
  released in earlier samples.

- level:

  Confidence level.

- .by:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional columns identifying separate studies.

## Value

A `<pop_result>` with two rows per study (`method` is `"schnabel"` or
`"schumacher_eschmeyer"`) and columns `N`, `conf.low`, `conf.high` and
`samples`.

## References

Schnabel, Z. E. (1938). The estimation of the total fish population of a
lake. *American Mathematical Monthly*, 45, 348-352.
[doi:10.1080/00029890.1938.11990818](https://doi.org/10.1080/00029890.1938.11990818)

Krebs, C. J. (1999). *Ecological Methodology*. 2nd edition. Addison
Wesley Longman, Menlo Park.

## See also

Other capture-recapture:
[`pop_closed()`](https://tidypopr.in4metrix.dev/reference/pop_closed.md),
[`pop_jolly_seber()`](https://tidypopr.in4metrix.dev/reference/pop_jolly_seber.md),
[`pop_robust_design()`](https://tidypopr.in4metrix.dev/reference/pop_robust_design.md)

## Examples

``` r
# An illustrative multiple-census study
sunfish <- tibble::tibble(
  caught = c(10, 27, 17, 7, 1, 5, 6, 15, 9, 18, 16, 5, 7, 19),
  recaptured = c(0, 0, 0, 0, 0, 1, 2, 1, 5, 5, 4, 2, 2, 3)
)
pop_schnabel(sunfish, caught, recaptured)
#> # A pop_result: schnabel: 2 x 5
#>   method                   N conf.low conf.high samples
#>   <chr>                <dbl>    <dbl>     <dbl>   <int>
#> 1 schnabel              413.     283.      624.      14
#> 2 schumacher_eschmeyer  413.     291.      712.      14
```
