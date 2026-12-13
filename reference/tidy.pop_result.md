# Tidy, glance and augment tidypopr results

Summarise tidypopr analyses in the broom style. What each method returns
depends on the analysis:

## Usage

``` r
# S3 method for class 'pop_result'
tidy(x, level = 0.95, ...)

# S3 method for class 'pop_result'
glance(x, ...)

# S3 method for class 'pop_result'
augment(x, ...)

# S3 method for class 'pop_stock_recruit_fit'
tidy(x, ...)

# S3 method for class 'pop_stock_recruit_fit'
glance(x, ...)
```

## Arguments

- x:

  A `<pop_result>` or a fitted model object from tidypopr.

- level:

  Confidence level for
  [`tidy()`](https://generics.r-lib.org/reference/tidy.html).

- ...:

  Not used.

## Value

A tibble.

## Details

- [`tidy()`](https://generics.r-lib.org/reference/tidy.html) gives
  parameter estimates with standard errors and confidence limits where
  available (growth models, Gompertz state-space models, vital rate
  regressions of IPMs, capture probabilities, CJS estimates, detection
  function parameters and the incidence function model). For other
  analyses it returns the result as a plain tibble.

- [`glance()`](https://generics.r-lib.org/reference/glance.html) gives
  one-row-per-fit summaries: the best growth model in each series, LTRE
  totals, bootstrap intervals for F-statistics, or a Wright-Fisher
  summary. For other analyses it returns the result as a plain tibble.

- [`augment()`](https://generics.r-lib.org/reference/augment.html) gives
  fitted values and residuals of growth models, smoothed abundances,
  extinction risk curves, IPM stable size distributions, patch-level IFM
  fits, isolation-by-distance pairs, per-locus bottleneck statistics and
  surplus production trajectories.

## Examples

``` r
fit <- pop_growth_fit(lynx_hudson, year, trappings, model = c("ricker", "gompertz"))
tidy(fit)
#> # A tibble: 4 × 6
#>   model    term  estimate std.error conf.low conf.high
#>   <chr>    <chr>    <dbl>     <dbl>    <dbl>     <dbl>
#> 1 ricker   r        0.268    0.103    0.0664     0.469
#> 2 ricker   K     1661.     460.     759.      2563.   
#> 3 gompertz r        0.230    0.0725   0.0885     0.373
#> 4 gompertz K      882.     316.     262.      1502.   
glance(fit)
#> # A tibble: 1 × 10
#>   model        r     K theta sigma n_obs loglik  aicc delta_aicc weight
#>   <chr>    <dbl> <dbl> <dbl> <dbl> <int>  <dbl> <dbl>      <dbl>  <dbl>
#> 1 gompertz 0.230  882.    NA 0.782   113  -133.  271.          0  0.608
head(augment(fit))
#> # A tibble: 6 × 8
#>   model   time     n n_next    dt growth_rate .fitted  .resid
#>   <chr>  <int> <dbl>  <dbl> <int>       <dbl>   <dbl>   <dbl>
#> 1 ricker  1821   269    321     1       0.177  0.224  -0.0475
#> 2 ricker  1822   321    585     1       0.600  0.216   0.384 
#> 3 ricker  1823   585    871     1       0.398  0.173   0.225 
#> 4 ricker  1824   871   1475     1       0.527  0.127   0.400 
#> 5 ricker  1825  1475   2821     1       0.648  0.0299  0.618 
#> 6 ricker  1826  2821   3928     1       0.331 -0.187   0.518 
```
