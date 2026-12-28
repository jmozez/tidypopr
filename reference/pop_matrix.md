# Analyse a matrix population model

Eigen-analysis of a stage- or age-structured projection matrix (Caswell
2001): the asymptotic population growth rate, the stable stage
distribution, reproductive values, the damping ratio, the sensitivity
and elasticity of the growth rate to every matrix entry, and, when the
fertilities are given, the net reproductive rate and generation time.

## Usage

``` r
pop_matrix(x, fertility = 1)
```

## Arguments

- x:

  A square projection matrix, or a data frame with columns `from`, `to`
  and `value` (one row per non-zero transition).

- fertility:

  Which entries are fertilities: a matrix of the same size holding them,
  or the row numbers that hold them (default the first row, as in a
  Leslie matrix). Set to `NULL` to skip `R0` and generation time.

## Value

A `pop_matrix_fit` tibble with one row per stage (`stable` stage
distribution, `reproductive` value, scaled so the first stage is 1).
[`glance()`](https://generics.r-lib.org/reference/glance.html) gives
`lambda`, `log_lambda`, the `damping_ratio`, `R0` and `generation_time`;
[`pop_sensitivity()`](https://tidypopr.in4metrix.dev/reference/pop_sensitivity.md)
the sensitivities and elasticities;
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
the elasticities.

## References

Caswell H (2001). *Matrix Population Models: Construction, Analysis, and
Interpretation*, 2nd edition. Sinauer, Sunderland.

## Examples

``` r
fert <- teasel * 0
fert[, "flowering"] <- teasel[, "flowering"]
fit <- pop_matrix(teasel, fertility = fert)
fit
#> # A tibble: 6 × 3
#>   stage      stable reproductive
#>   <fct>       <dbl>        <dbl>
#> 1 seed1     0.638         1     
#> 2 seed2     0.264         0.0270
#> 3 small     0.0122        6.31  
#> 4 medium    0.0693       36.6   
#> 5 large     0.0122      246.    
#> 6 flowering 0.00462     711.    
glance(fit)
#> # A tibble: 1 × 6
#>   lambda log_lambda damping_ratio    R0 generation_time stages
#>    <dbl>      <dbl>         <dbl> <dbl>           <dbl>  <int>
#> 1   2.33      0.848          1.32  14.4            3.15      6
pop_sensitivity(fit)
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
