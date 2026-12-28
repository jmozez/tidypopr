# Hudson's Bay Company lynx trappings

Annual numbers of Canadian lynx (*Lynx canadensis*) trapped in the
Mackenzie River district of north-west Canada, 1821 to 1934, the classic
example of cyclic population dynamics. A tidy copy of
[datasets::lynx](https://rdrr.io/r/datasets/lynx.html).

## Usage

``` r
lynx_hudson
```

## Format

A tibble with 114 rows and 2 columns:

- year:

  Year.

- trappings:

  Number of lynx trapped.

## Source

Distributed with R in the `datasets` package (Brockwell and Davis,
1991), from Elton and Nicholson (1942).

## References

Elton, C. and Nicholson, M. (1942). The ten-year cycle in numbers of the
lynx in Canada. *Journal of Animal Ecology*, 11, 215-244.
[doi:10.2307/1358](https://doi.org/10.2307/1358)

## Examples

``` r
lynx_hudson
#> # A tibble: 114 × 2
#>     year trappings
#>    <int>     <dbl>
#>  1  1821       269
#>  2  1822       321
#>  3  1823       585
#>  4  1824       871
#>  5  1825      1475
#>  6  1826      2821
#>  7  1827      3928
#>  8  1828      5943
#>  9  1829      4950
#> 10  1830      2577
#> # ℹ 104 more rows
```
