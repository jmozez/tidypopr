# Simulated fishery catch and CPUE (simulated)

**Simulated data.** Annual catch and catch per unit effort (CPUE) from a
stock following the Schaefer surplus production model.

## Usage

``` r
fishery_sim
```

## Format

A tibble with 35 rows and 3 columns, `year`, `catch` (tonnes) and
`cpue`.

## Source

Simulated (`data-raw/extra-datasets.R`).

## Details

True values: \\r = 0.4\\, \\K = 10000\\ t, catchability \\q = 0.0005\\,
starting biomass \\K\\, log-normal CPUE error with standard deviation
0.1. So MSY = 1000 t and \\B\_{MSY}\\ = 5000 t.

## Examples

``` r
fishery_sim
#> # A tibble: 35 × 3
#>     year catch  cpue
#>    <int> <dbl> <dbl>
#>  1  1991   200  4.71
#>  2  1992   279  4.91
#>  3  1993   357  4.12
#>  4  1994   436  4.10
#>  5  1995   514  5.17
#>  6  1996   593  4.09
#>  7  1997   671  4.99
#>  8  1998   750  4.53
#>  9  1999   829  4.12
#> 10  2000   907  3.62
#> # ℹ 25 more rows
```
