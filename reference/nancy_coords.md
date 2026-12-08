# Locations of the Nancy cat colonies

Relative coordinates of the 17 colonies in
[nancy_cats](https://tidypopr.in4metrix.dev/reference/nancy_cats.md).

## Usage

``` r
nancy_coords
```

## Format

A tibble with 17 rows and 3 columns:

- colony:

  Colony.

- x,y:

  Coordinates (arbitrary planar units).

## Source

The CRAN package adegenet (`nancycats@other$xy`).

## Examples

``` r
nancy_coords
#> # A tibble: 17 × 3
#>    colony     x     y
#>    <chr>  <dbl> <dbl>
#>  1 P01     263. 171. 
#>  2 P02     184. 122. 
#>  3 P03     391. 255. 
#>  4 P04     459.  41.7
#>  5 P05     183. 219. 
#>  6 P06     335. 345. 
#>  7 P07     359. 375. 
#>  8 P08     271.  67.9
#>  9 P09     257. 150. 
#> 10 P10     271.  17.0
#> 11 P11     493. 237. 
#> 12 P12     305.  85.3
#> 13 P13     463.  86.8
#> 14 P14     430. 291. 
#> 15 P15     531. 115. 
#> 16 P16     408.  99.9
#> 17 P17     345. 252. 
```
