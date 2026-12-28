# Snowshoe hare capture histories

Capture histories of 68 snowshoe hares (*Lepus americanus*) live-trapped
on six consecutive days, a classic closed population dataset.

## Usage

``` r
snowshoe_hares
```

## Format

A tibble with 68 rows and 1 column:

- ch:

  Capture history over six occasions.

## Source

Burnham and Cushwa, as published by Otis et al. (1978); redistributed in
the CRAN package Rcapture.

## References

Otis, D. L., Burnham, K. P., White, G. C. and Anderson, D. R. (1978).
Statistical inference from capture data on closed animal populations.
*Wildlife Monographs*, 62, 3-135.

## Examples

``` r
pop_closed(pop_capture(snowshoe_hares, ch), model = "M0")
#> # A pop_result: closed: 1 x 10
#>   model     N std.error conf.low conf.high n_seen n_par loglik  aicc delta_aicc
#>   <chr> <dbl>     <dbl>    <dbl>     <dbl>  <dbl> <int>  <dbl> <dbl>      <dbl>
#> 1 M0     74.7      3.39     70.6      85.1     68     2  -39.5  83.1          0
```
