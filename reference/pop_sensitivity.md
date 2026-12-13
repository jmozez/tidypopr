# Sensitivities and elasticities of a matrix model

Sensitivities and elasticities of a matrix model

## Usage

``` r
pop_sensitivity(x)
```

## Arguments

- x:

  A
  [`pop_matrix()`](https://tidypopr.in4metrix.dev/reference/pop_matrix.md)
  result.

## Value

A tibble with one row per non-zero transition: `from`, `to`, the matrix
`value`, its `sensitivity` (the change in the growth rate per unit
change in the entry) and its `elasticity` (the proportional change;
elasticities sum to 1).

## Examples

``` r
pop_sensitivity(pop_matrix(teasel))
#> # A tibble: 17 × 5
#>    from      to          value sensitivity elasticity
#>    <fct>     <fct>       <dbl>       <dbl>      <dbl>
#>  1 large     flowering   0.75     0.911      0.293   
#>  2 flowering medium     30.2      0.0177     0.228   
#>  3 medium    large       0.245    1.79       0.187   
#>  4 flowering seed1     322.       0.000483   0.0667  
#>  5 seed1     large       0.008   16.4        0.0563  
#>  6 medium    flowering   0.023    5.16       0.0508  
#>  7 flowering large       0.862    0.119      0.0439  
#>  8 medium    medium      0.238    0.265      0.0271  
#>  9 large     large       0.167    0.315      0.0226  
#> 10 seed1     medium      0.007    2.44       0.00732 
#> 11 small     large       0.038    0.315      0.00513 
#> 12 flowering small       3.49     0.00305    0.00455 
#> 13 small     medium      0.125    0.0469     0.00251 
#> 14 seed1     small       0.013    0.421      0.00234 
#> 15 seed2     small       0.01     0.174      0.000746
#> 16 seed1     seed2       0.966    0.00180    0.000746
#> 17 small     small       0.125    0.00807    0.000432
```
