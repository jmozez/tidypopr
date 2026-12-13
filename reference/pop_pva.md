# Count-based population viability analysis

Estimates the risk that a population falls below a quasi-extinction
threshold, from a time series of counts, with the diffusion
approximation (Dennis et al. 1991; Morris and Doak 2002). The mean `mu`
and variance `sigma2` of the yearly log growth rate are estimated by
regression of \\\log(N\_{t+\tau}/N_t)/\sqrt{\tau}\\ on \\\sqrt{\tau}\\
through the origin, so the intervals between counts may differ. The
probability of reaching the threshold by each time is the inverse
Gaussian distribution function, with confidence limits from a parametric
bootstrap of `mu` (normal) and `sigma2` (chi-squared).

## Usage

``` r
pop_pva(
  data,
  time,
  count,
  threshold,
  horizon = 50,
  start = NULL,
  nboot = 1000,
  level = 0.95,
  seed = NULL
)
```

## Arguments

- data:

  A data frame with one row per count.

- time, count:

  Columns with the time (e.g. year) and the count.

- threshold:

  The quasi-extinction threshold (a number of individuals).

- horizon:

  How far ahead to compute the risk, in time units.

- start:

  The current size; default the last count.

- nboot:

  Bootstrap replicates for the confidence limits (0 for none).

- level:

  Confidence level.

- seed:

  Optional random seed for the bootstrap.

## Value

A `pop_pva` tibble with `time` and the cumulative probability of
quasi-extinction `prob` with `conf.low` and `conf.high`.
[`glance()`](https://generics.r-lib.org/reference/glance.html) gives
`mu`, `sigma2` and their confidence limits, the number of counts and the
probability by the horizon.

## References

Dennis B, Munholland PL, Scott JM (1991). Estimation of growth and
extinction parameters for endangered species. *Ecological Monographs*
61, 115-143. [doi:10.2307/1943004](https://doi.org/10.2307/1943004)

Morris WF, Doak DF (2002). *Quantitative Conservation Biology: Theory
and Practice of Population Viability Analysis*. Sinauer, Sunderland.

## Examples

``` r
risk <- pop_pva(grizzly, year, count, threshold = 20, horizon = 100, seed = 1)
glance(risk)
#> # A tibble: 1 × 13
#>       mu  mu_low mu_high sigma2 sigma2_low sigma2_high lambda_geometric counts
#>    <dbl>   <dbl>   <dbl>  <dbl>      <dbl>       <dbl>            <dbl>  <int>
#> 1 0.0213 -0.0162  0.0589 0.0131    0.00867      0.0218             1.02     39
#> # ℹ 5 more variables: start <int>, threshold <dbl>, horizon <dbl>,
#> #   prob_horizon <dbl>, prob_ultimate <dbl>
autoplot(risk)
```
