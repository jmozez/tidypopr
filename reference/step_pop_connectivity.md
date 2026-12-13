# Patch connectivity features

`step_pop_connectivity()` creates a *specification* of a recipe step
that adds Hanski's (1994) connectivity of each patch to the occupied
patches of the training set, \\S_i = \sum_j O_j \exp(-\alpha d\_{ij})
A_j^b\\, where the sum runs over training patches other than \\i\\
itself (patches at distance zero are skipped). The occupied source
patches are learnt by
[`recipes::prep()`](https://recipes.tidymodels.org/reference/prep.html),
so new patches are scored against the training landscape. Connectivity
is a key predictor in occupancy and species distribution models of
metapopulations.

## Usage

``` r
step_pop_connectivity(
  recipe,
  ...,
  occupied,
  area = NULL,
  alpha = 1,
  b = 0.5,
  role = "predictor",
  trained = FALSE,
  sources = NULL,
  columns = NULL,
  skip = FALSE,
  id = recipes::rand_id("pop_connectivity")
)

# S3 method for class 'step_pop_connectivity'
tidy(x, ...)
```

## Arguments

- recipe:

  A recipe object.

- ...:

  Selector functions choosing exactly two coordinate columns, x then y.

- occupied:

  Name of the occupancy column (0 or 1) in the training data.

- area:

  Optional name of a patch area column in the training data.

- alpha:

  Dispersal parameter (inverse mean dispersal distance).

- b:

  Scaling of emigration with source patch area.

- role:

  Role for the new columns.

- trained:

  A logical to indicate if the step has been trained.

- sources:

  Learnt source patches. Filled in by
  [`recipes::prep()`](https://recipes.tidymodels.org/reference/prep.html).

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
step, a tibble with columns `terms`, `n_sources` and `id` is returned.

## References

Hanski, I. (1994). A practical model of metapopulation dynamics.
*Journal of Animal Ecology*, 63, 151-162.
[doi:10.2307/5591](https://doi.org/10.2307/5591)

## See also

Other tidypopr recipe steps:
[`step_pop_density_lags()`](https://tidypopr.in4metrix.dev/reference/step_pop_density_lags.md),
[`step_pop_growth_rate()`](https://tidypopr.in4metrix.dev/reference/step_pop_growth_rate.md)

## Examples

``` r
snap <- dplyr::filter(metapop_sim, year == 10)
rec <- recipes::recipe(occupied ~ x + y + area, data = snap) |>
  step_pop_connectivity(x, y, occupied = "occupied", area = "area", alpha = 1) |>
  recipes::prep()
head(recipes::bake(rec, new_data = NULL))
#> # A tibble: 6 × 5
#>       x     y  area occupied connectivity
#>   <dbl> <dbl> <dbl>    <int>        <dbl>
#> 1  5.85  9.15 0.878        0       0.271 
#> 2  1.14  2.87 0.913        0       0.908 
#> 3  6.84  6.74 0.701        0       1.63  
#> 4  9.93  7.34 1.23         0       0.184 
#> 5  5.35  4.42 0.415        1       4.28  
#> 6  9.67  8.48 0.343        0       0.0969
```
