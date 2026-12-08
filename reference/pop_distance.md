# Distance sampling density estimation

`pop_distance()` fits a detection function to perpendicular distances
(line transects) or radial distances (point transects) by maximum
likelihood and estimates density (Buckland et al., 2001). The keys are
the half-normal, \\g(x) = \exp(-x^2 / 2\sigma^2)\\, and the hazard rate,
\\g(x) = 1 - \exp\[-(x/\sigma)^{-b}\]\\. With line length (or number of
points) \\L\\ and \\n\\ detections within truncation distance \\w\\,
\$\$\hat D = \frac{n}{2 L \hat\mu} \\\\ \textrm{(lines)}, \qquad \hat D
= \frac{n}{L \hat\nu} \\\\ \textrm{(points)}\$\$ where \\\mu = \int_0^w
g(x)\\dx\\ is the effective strip half-width and \\\nu = 2\pi\int_0^w r
g(r)\\dr\\ the effective area per point. The variance combines the
detection function (delta method) and the encounter rate, which is
assumed Poisson.

## Usage

``` r
pop_distance(
  .data,
  distance,
  effort,
  transect = c("line", "point"),
  key = "half_normal",
  truncation = NULL,
  area = NULL,
  level = 0.95
)
```

## Arguments

- .data:

  A data frame with one row per detection.

- distance:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Column of distances.

- effort:

  Total line length or number of points, in units that match `distance`.

- transect:

  `"line"` or `"point"`.

- key:

  One or both of `"half_normal"` and `"hazard_rate"`.

- truncation:

  Truncation distance \\w\\. `NULL` uses the largest distance.

- area:

  Optional area of the study region, to give abundance.

- level:

  Confidence level (log-normal intervals).

## Value

A `<pop_result>` with one row per key and columns `key`, `n`, `esw`
(effective strip half-width, lines) or `eda` (effective detection area
per point, points), `p_detect` (average detection probability within
\\w\\), `density`, `std.error`, `conf.low`, `conf.high`, `abundance`
(when `area` is given), `aic` and `delta_aic`.
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
shows the fitted detection function over the distance histogram.

## References

Buckland, S. T., Anderson, D. R., Burnham, K. P., Laake, J. L.,
Borchers, D. L. and Thomas, L. (2001). *Introduction to Distance
Sampling*. Oxford University Press, Oxford.

## Examples

``` r
pop_distance(line_transects, distance, effort = 50, truncation = 40,
             key = c("half_normal", "hazard_rate"))
#> # A pop_result: distance: 2 x 11
#>   key            n   esw p_detect density std.error conf.low conf.high abundance
#>   <chr>      <int> <dbl>    <dbl>   <dbl>     <dbl>    <dbl>     <dbl>     <dbl>
#> 1 half_norm…   403  20.2    0.504   0.200    0.0127    0.177     0.226        NA
#> 2 hazard_ra…   403  22.0    0.550   0.183    0.0131    0.159     0.211        NA
#> # ℹ 2 more variables: aic <dbl>, delta_aic <dbl>
```
