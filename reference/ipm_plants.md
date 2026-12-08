# Simulated plant size and fate data for an IPM (simulated)

**Simulated data.** Individual size (log scale), survival, growth and
seed production of a perennial plant over one transition, with new
recruits (rows with missing `size`), laid out for
[`pop_ipm()`](https://tidypopr.in4metrix.dev/reference/pop_ipm.md).

## Usage

``` r
ipm_plants
```

## Format

A tibble with one row per individual and 5 columns:

- id:

  Individual.

- size:

  Size at time t (`NA` for recruits).

- size_next:

  Size at time t + 1 (`NA` if dead).

- surv:

  Survival (0 or 1).

- fec:

  Seeds produced at time t.

## Source

Simulated.

## Details

True values: survival \\\mathrm{logit}\\ s(z) = -1 + 0.8z\\; growth \\z'
\sim N(0.9 + 0.75z, 0.5^2)\\; seeds \\\log f(z) = -2 + 0.9z\\; recruit
size \\N(1.5, 0.5^2)\\; establishment probability 0.02. 600 adults with
\\z \sim N(3.5, 1.2^2)\\. Built by `data-raw/extra-datasets.R`.

## Examples

``` r
ipm_plants
#> # A tibble: 664 × 5
#>       id  size size_next  surv   fec
#>    <int> <dbl>     <dbl> <int> <int>
#>  1     1  5.17      4.46     1    16
#>  2     2  3.42      3.37     1     1
#>  3     3  3.73      4.65     1     3
#>  4     4  1.68     NA        0     0
#>  5     5  3.38      2.88     1     3
#>  6     6  4.87      4.02     1    17
#>  7     7  3.29      2.69     1     4
#>  8     8  2.96      2.87     1     4
#>  9     9  2.08      3.04     1     1
#> 10    10  4.92      4.61     1    12
#> # ℹ 654 more rows
```
