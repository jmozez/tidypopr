# Simulated line transect distances (simulated)

**Simulated data.** Perpendicular distances (metres) of animals detected
from 5000 m of transect line.

## Usage

``` r
line_transects
```

## Format

A tibble with 2 columns, `id` and `distance`.

## Source

Simulated (`data-raw/extra-datasets.R`).

## Details

True values: density 0.002 animals per square metre (20 per hectare),
half-normal detection with \\\sigma = 15\\ m, animals distributed
uniformly to 60 m from the line.

## Examples

``` r
pop_distance(line_transects, distance, effort = 5000, truncation = 40)
#> # A pop_result: distance: 1 x 11
#>   key            n   esw p_detect density std.error conf.low conf.high abundance
#>   <chr>      <int> <dbl>    <dbl>   <dbl>     <dbl>    <dbl>     <dbl>     <dbl>
#> 1 half_norm…   403  20.2    0.504 0.00200  0.000127  0.00177   0.00226        NA
#> # ℹ 2 more variables: aic <dbl>, delta_aic <dbl>
```
