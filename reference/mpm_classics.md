# Classic matrix population models

Three widely used stage-structured projection matrices, as a
[`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md) with
survival-growth (`U`) and reproduction (`F`) submatrices.

## Usage

``` r
mpm_classics
```

## Format

A `<pop_mpm>` with 3 rows and 7 columns:

- species:

  Scientific name.

- common_name:

  Common name.

- kingdom:

  `"Plantae"` or `"Animalia"`.

- source:

  Original publication of the matrix.

- A:

  Projection matrix (list column).

- U:

  Survival and growth submatrix.

- F:

  Reproduction submatrix.

## Source

Werner, P. A. and Caswell, H. (1977). Population growth rates and age
versus stage-distribution models for teasel (*Dipsacus sylvestris*
Huds.). *Ecology*, 58, 1103-1111.
[doi:10.2307/1936930](https://doi.org/10.2307/1936930)

Brault, S. and Caswell, H. (1993). Pod-specific demography of killer
whales (*Orcinus orca*). *Ecology*, 74, 1444-1454.
[doi:10.2307/1940073](https://doi.org/10.2307/1940073)

Crowder, L. B., Crouse, D. T., Heppell, S. S. and Martin, T. H. (1994).
Predicting the impact of turtle excluder devices on loggerhead sea
turtle populations. *Ecological Applications*, 4, 437-445.
[doi:10.2307/1941948](https://doi.org/10.2307/1941948)

## Details

Teasel (*Dipsacus sylvestris*) has six stages from dormant seeds to
flowering plants (\\\lambda \approx 2.33\\); the killer whale (*Orcinus
orca*) matrix has four female stages (\\\lambda \approx 1.025\\); the
loggerhead sea turtle (*Caretta caretta*) matrix has five stages, from
eggs and hatchlings to adults (\\\lambda \approx 0.952\\) and motivated
the use of turtle excluder devices in shrimp trawls. This is the
five-stage matrix of Crowder et al. (1994), which pools the novice,
remigrant and mature breeders of the seven-stage model of Crouse et al.
(1987) into one adult stage, so its fecundities are 4.665 (subadults)
and 61.896 (adults); the seven-stage model, with fecundities 127, 4 and
80, has \\\lambda \approx 0.945\\. The values agree with the copy of the
Crowder et al. matrix in Donovan and Welden (2002, exercise 12). Matrix
values are taken from the original publications (the teasel and killer
whale matrices as redistributed in the CRAN package popbio). COMPADRE
and COMADRE versions of these matrices are released under CC BY-SA 4.0
and are not bundled; use
[`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md) to
analyse them.

## References

Crouse, D. T., Crowder, L. B. and Caswell, H. (1987). A stage-based
population model for loggerhead sea turtles and implications for
conservation. *Ecology*, 68, 1412-1423.
[doi:10.2307/1939225](https://doi.org/10.2307/1939225)

Donovan, T. M. and Welden, C. W. (2002). *Spreadsheet Exercises in
Ecology and Evolution*. Sinauer, Sunderland.

## Examples

``` r
mpm_classics
#> # A pop_mpm: 3 matrices (6, 4, 5 stages) in `A`
#>   species             common_name      kingdom source A        U        F       
#>   <chr>               <chr>            <chr>   <chr>  <list>   <list>   <list>  
#> 1 Dipsacus sylvestris Teasel           Plantae Werne… <dbl[…]> <dbl[…]> <dbl[…]>
#> 2 Orcinus orca        Killer whale     Animal… Braul… <dbl[…]> <dbl[…]> <dbl[…]>
#> 3 Caretta caretta     Loggerhead sea … Animal… Crowd… <dbl[…]> <dbl[…]> <dbl[…]>
pop_life_history(mpm_classics)
#> # A pop_mpm: 3 matrices (6, 4, 5 stages) in `A`
#>   species    common_name kingdom source A        U        F        lambda     r0
#>   <chr>      <chr>       <chr>   <chr>  <list>   <list>   <list>    <dbl>  <dbl>
#> 1 Dipsacus … Teasel      Plantae Werne… <dbl[…]> <dbl[…]> <dbl[…]>  2.33  14.4  
#> 2 Orcinus o… Killer wha… Animal… Braul… <dbl[…]> <dbl[…]> <dbl[…]>  1.03   2.01 
#> 3 Caretta c… Loggerhead… Animal… Crowd… <dbl[…]> <dbl[…]> <dbl[…]>  0.952  0.455
#> # ℹ 3 more variables: generation_time <dbl>, life_expectancy <dbl>,
#> #   p_reproduce <dbl>
```
