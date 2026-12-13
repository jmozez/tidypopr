# Lagged log density features

`step_pop_density_lags()` creates a *specification* of a recipe step
that adds lagged (log) abundance columns, \\\log(N\_{t-k} + c)\\ for
each \\k\\ in `lags`. These are the predictors of density-dependent
(Ricker, Gompertz and higher order autoregressive) population models
(Royama, 1992). The data must hold a single time series in time order.

## Usage

``` r
step_pop_density_lags(
  recipe,
  ...,
  role = "predictor",
  trained = FALSE,
  lags = 1,
  log = TRUE,
  offset = 0,
  columns = NULL,
  skip = FALSE,
  id = recipes::rand_id("pop_density_lags")
)

# S3 method for class 'step_pop_density_lags'
tidy(x, ...)
```

## Arguments

- recipe:

  A recipe object.

- ...:

  Selector functions choosing the abundance columns.

- role:

  Role for the new columns.

- trained:

  A logical to indicate if the step has been trained.

- lags:

  Positive whole numbers giving the lags.

- log:

  Take logs?

- offset:

  Constant added before taking logs (for zero counts).

- columns:

  The selected columns. Filled in by
  [`recipes::prep()`](https://recipes.tidymodels.org/reference/prep.html).

- skip:

  Should the step be skipped when the recipe is baked by
  [`recipes::bake()`](https://recipes.tidymodels.org/reference/bake.html)?

- id:

  A character string that is unique to this step.

- x:

  A step object.

## Value

An updated version of `recipe` with the new step added. When you
[tidy()](https://recipes.tidymodels.org/reference/tidy.recipe.html) this
step, a tibble with columns `terms`, `lag` and `id` is returned.

## References

Royama, T. (1992). *Analytical Population Dynamics*. Chapman and Hall,
London.
[doi:10.1007/978-94-011-2916-9](https://doi.org/10.1007/978-94-011-2916-9)

## See also

Other tidypopr recipe steps:
[`step_pop_connectivity()`](https://tidypopr.in4metrix.dev/reference/step_pop_connectivity.md),
[`step_pop_growth_rate()`](https://tidypopr.in4metrix.dev/reference/step_pop_growth_rate.md)

## Examples

``` r
rec <- recipes::recipe(trappings ~ ., data = lynx_hudson) |>
  step_pop_density_lags(trappings, lags = 1:2) |>
  recipes::prep()
head(recipes::bake(rec, new_data = NULL))
#> # A tibble: 6 × 4
#>    year trappings trappings_loglag1 trappings_loglag2
#>   <int>     <dbl>             <dbl>             <dbl>
#> 1  1821       269             NA                NA   
#> 2  1822       321              5.59             NA   
#> 3  1823       585              5.77              5.59
#> 4  1824       871              6.37              5.77
#> 5  1825      1475              6.77              6.37
#> 6  1826      2821              7.30              6.77
```
