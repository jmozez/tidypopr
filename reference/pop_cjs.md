# Survival from capture histories: Cormack-Jolly-Seber models

Fits Cormack-Jolly-Seber models (Lebreton et al. 1992) by maximum
likelihood to the capture histories of marked animals: apparent survival
`phi` between occasions and recapture probability `p` at each occasion,
either constant or varying with time. In the full time model the last
survival and recapture probabilities cannot be separated; only their
product is estimable, and it is reported as `phi x p`.

## Usage

``` r
pop_cjs(
  data,
  history = NULL,
  id = NULL,
  occasion = NULL,
  model = "constant",
  level = 0.95
)
```

## Arguments

- data:

  A data frame with one row per animal and a column of capture histories
  ("1001..."), or one row per capture with an animal identifier and an
  occasion number.

- history:

  Column with capture histories (first form).

- id, occasion:

  Columns with animal and occasion (second form).

- model:

  `"constant"` (`phi(.) p(.)`), `"time"` (`phi(t) p(t)`), `"phi_time"`
  (`phi(t) p(.)`) or `"p_time"` (`phi(.) p(t)`), or several to compare.

- level:

  Confidence level (intervals on the logit scale).

## Value

A `pop_cjs` tibble with one row per model and parameter: `parameter`,
`interval` (the occasion or interval it applies to), `estimate`,
`std.error`, `conf.low` and `conf.high`.
[`glance()`](https://generics.r-lib.org/reference/glance.html) gives the
log-likelihood, number of parameters, AIC, AICc and delta AICc for each
model.

## References

Lebreton J-D, Burnham KP, Clobert J, Anderson DR (1992). Modeling
survival and testing biological hypotheses using marked animals: a
unified approach with case studies. *Ecological Monographs* 62, 67-118.
[doi:10.2307/2937171](https://doi.org/10.2307/2937171)

## Examples

``` r
cjs <- pop_cjs(dipper, history = ch, model = c("constant", "phi_time"))
glance(cjs)
#> # A tibble: 2 × 9
#>   model    loglik n_par   aic  aicc animals occasions converged delta_aicc
#>   <chr>     <dbl> <dbl> <dbl> <dbl>   <int>     <int> <lgl>          <dbl>
#> 1 constant  -333.     2  671.  671.     255         7 TRUE            0   
#> 2 phi_time  -330.     7  674.  674.     255         7 TRUE            3.30
cjs
#> # A tibble: 9 × 7
#>   model    parameter interval estimate std.error conf.low conf.high
#>   <chr>    <chr>     <chr>       <dbl>     <dbl>    <dbl>     <dbl>
#> 1 constant phi       all         0.560    0.0251    0.511     0.609
#> 2 constant p         all         0.903    0.0286    0.830     0.946
#> 3 phi_time phi       1-2         0.626    0.112     0.396     0.810
#> 4 phi_time phi       2-3         0.454    0.0666    0.329     0.585
#> 5 phi_time phi       3-4         0.478    0.0585    0.367     0.592
#> 6 phi_time phi       4-5         0.624    0.0570    0.508     0.728
#> 7 phi_time phi       5-6         0.608    0.0548    0.497     0.709
#> 8 phi_time phi       6-7         0.583    0.0572    0.469     0.689
#> 9 phi_time p         all         0.902    0.0291    0.829     0.946
```
