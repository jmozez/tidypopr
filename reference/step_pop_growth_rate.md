# Population growth rate features

`step_pop_growth_rate()` creates a *specification* of a recipe step that
adds the realised per-capita growth rate of abundance columns,
\\\log(N_t + c) - \log(N\_{t-k} + c)\\, where \\k\\ is `lag` and \\c\\
is `offset`. The data must hold a single time series in time order; the
first `lag` rows get `NA`.

## Usage

``` r
step_pop_growth_rate(
  recipe,
  ...,
  role = "predictor",
  trained = FALSE,
  lag = 1,
  offset = 0,
  columns = NULL,
  skip = FALSE,
  id = recipes::rand_id("pop_growth_rate")
)

# S3 method for class 'step_pop_growth_rate'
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

- lag:

  Number of time steps.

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

## See also

Other tidypopr recipe steps:
[`step_pop_connectivity()`](https://tidypopr.in4metrix.dev/reference/step_pop_connectivity.md),
[`step_pop_density_lags()`](https://tidypopr.in4metrix.dev/reference/step_pop_density_lags.md)

## Examples

``` r
rec <- recipes::recipe(trappings ~ year, data = lynx_hudson) |>
  step_pop_growth_rate(trappings, role = "predictor") |>
  recipes::prep()
head(recipes::bake(rec, new_data = NULL))
#> # A tibble: 6 × 3
#>    year trappings trappings_growth
#>   <int>     <dbl>            <dbl>
#> 1  1821       269           NA    
#> 2  1822       321            0.177
#> 3  1823       585            0.600
#> 4  1824       871            0.398
#> 5  1825      1475            0.527
#> 6  1826      2821            0.648
```
