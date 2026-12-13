# Diploid genotype tibbles

`pop_genotypes()` marks a long data frame of diploid genotypes (one row
per individual and locus, with the two alleles in separate columns) for
the population genetics functions. Alleles can be numbers (such as
microsatellite sizes) or strings (such as SNP bases); missing genotypes
are `NA`. The columns are recorded, so later functions such as
[`pop_diversity()`](https://tidypopr.in4metrix.dev/reference/pop_diversity.md)
and
[`pop_differentiation()`](https://tidypopr.in4metrix.dev/reference/pop_differentiation.md)
do not need them named again. To use
[`pop_hwe()`](https://tidypopr.in4metrix.dev/reference/pop_hwe.md) or
[`pop_fst()`](https://tidypopr.in4metrix.dev/reference/pop_fst.md),
which take a single genotype string such as `"104/112"`, paste the two
allele columns with `sep = "/"`.

## Usage

``` r
pop_genotypes(.data, ind, locus, allele1, allele2, pop = NULL)

new_pop_genotypes(
  x = tibble::tibble(ind = character(), locus = character(), allele1 = character(),
    allele2 = character()),
  cols = c(ind = "ind", locus = "locus", allele1 = "allele1", allele2 = "allele2")
)

is_pop_genotypes(x)
```

## Arguments

- .data:

  A data frame or tibble in long format.

- ind, locus, allele1, allele2:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Columns holding the individual, the locus and the two alleles.

- pop:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  Optional column holding the population or sample. `NULL` treats all
  individuals as one population.

- x:

  For `new_pop_genotypes()`, a data frame. For `is_pop_genotypes()`, any
  object.

- cols:

  For `new_pop_genotypes()`, a named character vector with elements
  `ind`, `locus`, `allele1`, `allele2` and optionally `pop`.

## Value

`pop_genotypes()` and `new_pop_genotypes()` return a `<pop_genotypes>`,
a tibble subclass. `is_pop_genotypes()` returns a single logical.

## Examples

``` r
g <- pop_genotypes(nancy_cats, ind, locus, allele1, allele2, pop = colony)
g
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
g |> dplyr::filter(locus == "fca8") |> is_pop_genotypes()
#> [1] TRUE
```
