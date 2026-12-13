# Mountain golden heather matrices

Annual projection matrices for *Hudsonia montana*, a threatened shrub of
North Carolina, for 1985 to 1988, as a
[`pop_mpm()`](https://tidypopr.in4metrix.dev/reference/pop_mpm.md). Six
stages: seeds, seedlings and tiny, small, medium and large plants. The
year-to-year variation makes this the standard example of stochastic
demography.

## Usage

``` r
mpm_hudsonia
```

## Format

A `<pop_mpm>` with 4 rows and 5 columns:

- species:

  Scientific name.

- year:

  Starting year of the transition.

- A:

  Projection matrix (list column).

- U:

  Survival and growth submatrix.

- F:

  Reproduction submatrix (seed production and same-year seedling
  recruitment).

## Source

Frost (1990), as given by Morris and Doak (2002, chapter 7) and
redistributed in the CRAN package popbio.

## References

Frost, E. H. (1990). *The demography of Hudsonia montana, a rare shrub
of North Carolina*. MSc thesis, University of North Carolina, Chapel
Hill.

Morris, W. F. and Doak, D. F. (2002). *Quantitative Conservation
Biology*. Sinauer, Sunderland.

## Examples

``` r
pop_ltre(mpm_hudsonia)
#> # A pop_result: ltre: 84 x 7
#>     .row species           year from      to        difference contribution
#>    <int> <chr>            <int> <chr>     <chr>          <dbl>        <dbl>
#>  1     1 Hudsonia montana  1985 seed      seedlings  0.000050   0.000598   
#>  2     1 Hudsonia montana  1985 seedlings tiny       0.0000250  0.000000461
#>  3     1 Hudsonia montana  1985 tiny      seedlings  0.00055    0.0000363  
#>  4     1 Hudsonia montana  1985 tiny      tiny       0.107      0.0142     
#>  5     1 Hudsonia montana  1985 tiny      small     -0.0555    -0.0138     
#>  6     1 Hudsonia montana  1985 small     seedlings  0.0014     0.0000862  
#>  7     1 Hudsonia montana  1985 small     tiny      -0.0701    -0.00868    
#>  8     1 Hudsonia montana  1985 small     small     -0.0149    -0.00345    
#>  9     1 Hudsonia montana  1985 small     medium     0.0520     0.0143     
#> 10     1 Hudsonia montana  1985 small     large      0.0485     0.0151     
#> # ℹ 74 more rows
```
