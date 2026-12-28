# Plot tidypopr results

[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
draws a standard plot for each kind of result: growth rate against
density with fitted curves, smoothed state-space trajectories,
extinction risk curves, LTRE heat maps, IPM kernels, detection
functions, Wright-Fisher trajectories, pairwise differentiation,
isolation by distance, Kobe plots for surplus production, Jolly-Seber
and robust design abundance and bottleneck heterozygosity. For a
[`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md) it
draws the matrices as heat maps.

## Usage

``` r
# S3 method for class 'pop_mpm'
autoplot(object, ...)

# S3 method for class 'pop_result'
autoplot(object, ...)
```

## Arguments

- object:

  A `<pop_result>` or `<pop_mpm>`.

- ...:

  Not used.

## Value

A ggplot object.

## Examples

``` r
fit <- pop_growth_fit(lynx_hudson, year, trappings, model = c("ricker", "gompertz"))
autoplot(fit)

autoplot(mpm_classics[1:2, ])
```
