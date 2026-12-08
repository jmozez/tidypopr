# Microsatellite genotypes of urban cats in Nancy

Genotypes of 237 cats (*Felis catus*) from 17 colonies in Nancy, France,
at nine microsatellite loci, in long format.

## Usage

``` r
nancy_cats
```

## Format

A tibble with 2133 rows and 5 columns:

- ind:

  Individual identifier.

- colony:

  Colony (P01 to P17).

- locus:

  Microsatellite locus.

- allele1,allele2:

  Allele sizes (base pairs); `NA` when missing.

## Source

Collected by D. Pontier (UMR CNRS 5558, Lyon) and redistributed in the
CRAN package adegenet (dataset `nancycats`).

## See also

[nancy_coords](https://tidypopr.in4metrix.dev/reference/nancy_coords.md)
for colony locations.

## Examples

``` r
pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
#> # A pop_genotypes: 237 individuals, 9 loci, 17 populations
#>    ind   colony locus allele1 allele2
#>    <chr> <chr>  <chr>   <int>   <int>
#>  1 N215  P01    fca23     136     146
#>  2 N215  P01    fca37     208     208
#>  3 N215  P01    fca43     139     139
#>  4 N215  P01    fca45     116     120
#>  5 N215  P01    fca77     156     156
#>  6 N215  P01    fca78     142     148
#>  7 N215  P01    fca8       NA      NA
#>  8 N215  P01    fca90     199     199
#>  9 N215  P01    fca96     113     113
#> 10 N216  P01    fca23     146     146
#> # ℹ 2,123 more rows
```
