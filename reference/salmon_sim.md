# Simulated salmon stock and recruitment (simulated)

**Simulated data.** Spawners and resulting recruits over 40 brood years.

## Usage

``` r
salmon_sim
```

## Format

A tibble with 40 rows and 3 columns, `year`, `spawners` and `recruits`.

## Source

Simulated (`data-raw/extra-datasets.R`).

## Details

True values: Ricker \\R = 4 S e^{-0.001 S}\\ with log-normal error
(standard deviation 0.4).

## Examples

``` r
salmon_sim
#> # A tibble: 40 × 3
#>     year spawners recruits
#>    <int>    <dbl>    <dbl>
#>  1  1985      480     1703
#>  2  1986     1402     2012
#>  3  1987     1842     2101
#>  4  1988      640     1791
#>  5  1989      299     1231
#>  6  1990     1432     1216
#>  7  1991     1103     2583
#>  8  1992     1635     2322
#>  9  1993     1917      867
#> 10  1994      310      647
#> # ℹ 30 more rows
```
