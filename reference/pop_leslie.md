# Build an age-structured Leslie matrix

`pop_leslie()` builds a Leslie matrix from age-specific survival and
fecundity. Fecundities fill the first row and survival probabilities
fill the subdiagonal. If `survival` has the same length as `fecundity`,
its last element is the survival of the final, open-ended age class (a
"plus group") and sits in the bottom-right corner.

## Usage

``` r
pop_leslie(survival, fecundity)
```

## Arguments

- survival:

  Survival probabilities from each age class to the next.

- fecundity:

  Per-capita fecundities of each age class (in the units of the census:
  for a post-breeding census these include first-year survival).

## Value

A square matrix with dimnames `age1`, `age2`, and so on.

## References

Leslie, P. H. (1945). On the use of matrices in certain population
mathematics. *Biometrika*, 33, 183-212.
[doi:10.1093/biomet/33.3.183](https://doi.org/10.1093/biomet/33.3.183)

## See also

Other matrix models:
[`pop_ipm()`](https://tidypopr.in4metrix.dev/reference/pop_ipm.md),
[`pop_life_history()`](https://tidypopr.in4metrix.dev/reference/pop_life_history.md),
[`pop_ltre()`](https://tidypopr.in4metrix.dev/reference/pop_ltre.md),
[`pop_stoch_lambda()`](https://tidypopr.in4metrix.dev/reference/pop_stoch_lambda.md)

## Examples

``` r
pop_leslie(survival = c(0.5, 0.7, 0.8), fecundity = c(0, 1.2, 2.5, 3))
#>      age1 age2 age3 age4
#> age1  0.0  1.2  2.5    3
#> age2  0.5  0.0  0.0    0
#> age3  0.0  0.7  0.0    0
#> age4  0.0  0.0  0.8    0
pop_leslie(survival = c(0.5, 0.7, 0.8), fecundity = c(0, 1.2, 2.5))
#>      age1 age2 age3
#> age1  0.0  1.2  2.5
#> age2  0.5  0.0  0.0
#> age3  0.0  0.7  0.8
```
