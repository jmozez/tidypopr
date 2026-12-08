# Abundance from a two-sample mark-recapture study

Chapman's (1951) nearly unbiased form of the Lincoln-Petersen estimator,
with Seber's (1970) variance and a normal-theory interval.

## Usage

``` r
pop_lincoln(marked, caught, recaptured, level = 0.95)
```

## Arguments

- marked:

  Animals marked and released in the first sample.

- caught:

  Animals caught in the second sample.

- recaptured:

  Marked animals among those caught in the second sample.

- level:

  Confidence level.

## Value

A tibble with the estimate `N`, its standard error and confidence
limits. Several studies can be given as vectors.

## References

Chapman DG (1951). Some properties of the hypergeometric distribution
with applications to zoological sample censuses. *University of
California Publications in Statistics* 1, 131-160.

Seber GAF (1970). The effects of trap response on tag recapture
estimates. *Biometrics* 26, 13-22.
[doi:10.2307/2529040](https://doi.org/10.2307/2529040)

## Examples

``` r
pop_lincoln(marked = 200, caught = 150, recaptured = 30)
#> # A tibble: 1 × 7
#>   marked caught recaptured     N std.error conf.low conf.high
#>    <dbl>  <dbl>      <dbl> <dbl>     <dbl>    <dbl>     <dbl>
#> 1    200    150         30  978.      142.     700.     1256.
```
